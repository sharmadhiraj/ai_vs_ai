import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/data/side_models.dart';
import 'package:ai_vs_ai/data/side_models_source.dart';
import 'package:ai_vs_ai/features/debate/debate_history.dart';
import 'package:ai_vs_ai/features/debate/debate_prompts.dart';
import 'package:ai_vs_ai/features/debate/reply_cleaner.dart';
import 'package:ai_vs_ai/features/debate/repeat_detector.dart';
import 'package:ai_vs_ai/features/debate/stance_parser.dart';
import 'package:ai_vs_ai/features/speech/speaker.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/debate_stances.dart';
import 'package:ai_vs_ai/models/debate_turn.dart';
import 'package:flutter/foundation.dart';

enum DebateStatus { idle, running, stopped, finished, failed }

class DebateController extends ChangeNotifier {
  DebateController({
    required SideModelsSource source,
    Speaker speaker = const SilentSpeaker(),
    this.turnsPerRound = 8,
  }) : _source = source,
       _speaker = speaker;

  final SideModelsSource _source;
  final Speaker _speaker;
  final int turnsPerRound;

  final List<DebateTurn> _turns = [];
  SideModels? _models;
  DebateStances? _stances;
  DebateStatus _status = DebateStatus.idle;
  String _topic = "";
  String? _notice;
  bool _isSpeechOn = false;
  bool _isSpeechAvailable = false;
  bool _stopRequested = false;

  List<DebateTurn> get turns => List.unmodifiable(_turns);
  DebateStatus get status => _status;
  String get topic => _topic;
  String? get notice => _notice;
  bool get isSpeechOn => _isSpeechOn;
  bool get isSpeechAvailable => _isSpeechAvailable;
  bool get isRunning => _status == DebateStatus.running;
  bool get hasDebate => _turns.isNotEmpty || _status == DebateStatus.running;
  bool get isDemo => _models?.isDemo ?? false;
  bool get canContinue =>
      !isRunning &&
      _turns.isNotEmpty &&
      (_status == DebateStatus.stopped || _status == DebateStatus.finished);

  String labelOf(DebateSide side) => _models?.labelOf(side) ?? "";

  Future<void> init() async {
    _isSpeechAvailable = await _speaker.isAvailable();
    await refreshModels();
  }

  Future<void> refreshModels() async {
    _models = await _source.load();
    notifyListeners();
  }

  void toggleSpeech() {
    _isSpeechOn = !_isSpeechOn;
    if (!_isSpeechOn) _speaker.stop();
    notifyListeners();
  }

  Future<void> start(String topic) async {
    if (isRunning || topic.trim().isEmpty) return;
    _topic = topic.trim();
    _turns.clear();
    _stances = null;
    await refreshModels();
    await _run();
  }

  Future<void> continueDebate() async {
    if (!canContinue) return;
    await _run();
  }

  Future<void> stop() async {
    if (!isRunning) return;
    _stopRequested = true;
    await _speaker.stop();
  }

  void reset() {
    if (isRunning) return;
    _turns.clear();
    _stances = null;
    _topic = "";
    _notice = null;
    _status = DebateStatus.idle;
    notifyListeners();
  }

  Future<void> _run() async {
    _stopRequested = false;
    _notice = null;
    _status = DebateStatus.running;
    notifyListeners();
    try {
      _stances ??= await _frameTopic();
      if (_stances == null) {
        _notice = DebatePrompts.refusal;
        _status = DebateStatus.failed;
        return;
      }
      _status = await _playTurns();
    } on LlmException catch (e) {
      _notice = e.message;
      _status = DebateStatus.failed;
    } finally {
      notifyListeners();
    }
  }

  Future<DebateStances?> _frameTopic() async {
    final StringBuffer reply = StringBuffer();
    await for (final String delta in _models!.a.stream([
      ChatMessage(role: ChatRole.user, content: DebatePrompts.stances(_topic)),
    ], maxTokens: DebatePrompts.maxTokens)) {
      reply.write(delta);
    }
    final String text = reply.toString();
    if (StanceParser.isRefusal(text)) return null;
    return StanceParser.parse(text);
  }

  Future<DebateStatus> _playTurns() async {
    for (int i = 0; i < turnsPerRound; i++) {
      final DebateSide side = _turns.isEmpty
          ? DebateSide.a
          : _turns.last.side.opponent;
      final bool shouldContinue = await _takeTurn(side);
      if (_stopRequested) return DebateStatus.stopped;
      if (!shouldContinue) return DebateStatus.finished;
    }
    return DebateStatus.finished;
  }

  Future<bool> _takeTurn(DebateSide side) async {
    final List<ChatMessage> messages = DebateHistory.messagesFor(
      side: side,
      systemPrompt: DebatePrompts.system(
        side: side,
        topic: _topic,
        stance: _stances!.of(side),
      ),
      turns: _turns,
    );
    final List<DebateTurn> earlierOwnTurns = _turns
        .where((turn) => turn.side == side)
        .toList();
    _turns.add(DebateTurn(side: side, text: ""));
    final int index = _turns.length - 1;
    String raw = await _streamReply(side, messages, index);
    if (ReplyCleaner.strip(raw).isEmpty && !_stopRequested) {
      raw = await _streamReply(
        side,
        messages,
        index,
        maxTokens: DebatePrompts.retryMaxTokens,
      );
    }
    final String text = ReplyCleaner.finish(raw);
    if (text.isEmpty || StanceParser.isRefusal(text)) {
      _turns.removeAt(index);
      if (!_stopRequested) {
        _notice = text.isEmpty
            ? "The model returned no text. Try a model that does not think at length."
            : DebatePrompts.refusal;
      }
      return false;
    }
    _turns[index] = DebateTurn(side: side, text: text);
    notifyListeners();
    final bool isRepeat = RepeatDetector.isRepeat(text, earlierOwnTurns);
    if (isRepeat) {
      _notice = "They started repeating themselves, so the debate ends here.";
    }
    if (_stopRequested || isRepeat) return false;
    if (_isSpeechOn) await _speaker.speak(side, text);
    return true;
  }

  Future<String> _streamReply(
    DebateSide side,
    List<ChatMessage> messages,
    int index, {
    int maxTokens = DebatePrompts.maxTokens,
  }) async {
    final StringBuffer reply = StringBuffer();
    await for (final String delta
        in _models!.modelOf(side).stream(messages, maxTokens: maxTokens)) {
      reply.write(delta);
      _turns[index] = DebateTurn(
        side: side,
        text: ReplyCleaner.strip(reply.toString()),
      );
      notifyListeners();
      if (_stopRequested) break;
    }
    return reply.toString();
  }
}
