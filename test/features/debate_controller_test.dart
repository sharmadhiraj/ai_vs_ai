import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/data/side_models.dart';
import 'package:ai_vs_ai/data/side_models_source.dart';
import 'package:ai_vs_ai/features/debate/debate_controller.dart';
import 'package:ai_vs_ai/features/demo/scripted_chat_model.dart';
import 'package:ai_vs_ai/features/speech/speaker.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:flutter_test/flutter_test.dart';

class _Source implements SideModelsSource {
  _Source(this._create);

  final SideModels Function() _create;

  @override
  Future<SideModels> load() async => _create();
}

class _RecordingSpeaker implements Speaker {
  final List<String> spoken = [];

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> speak(DebateSide side, String text) async => spoken.add(text);

  @override
  Future<void> stop() async {}
}

class _FailingModel implements ChatModel {
  @override
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens}) {
    return Stream.error(const LlmException("The API key was rejected."));
  }
}

ScriptedChatModel _script(List<String> replies) =>
    ScriptedChatModel(replies, wordDelay: Duration.zero);

DebateController _controller(
  List<String> replies, {
  Speaker speaker = const SilentSpeaker(),
  int turns = 4,
}) {
  return DebateController(
    source: _Source(() {
      final ScriptedChatModel model = _script(replies);
      return SideModels(a: model, b: model, labelA: "m", labelB: "m");
    }),
    speaker: speaker,
    turnsPerRound: turns,
  );
}

const _stances = "Cats win\nDogs win";

void main() {
  test("plays alternating turns and finishes the round", () async {
    final DebateController debate = _controller([
      _stances,
      "Cats are clean.",
      "Dogs are loyal.",
      "Cats need no walks.",
      "Dogs keep you fit.",
    ]);

    await debate.start("Cats vs dogs");

    expect(debate.status, DebateStatus.finished);
    expect(debate.turns.map((t) => t.side), [
      DebateSide.a,
      DebateSide.b,
      DebateSide.a,
      DebateSide.b,
    ]);
    expect(debate.turns.first.text, "Cats are clean.");
    expect(debate.canContinue, isTrue);
  });

  test("continue adds another round without reframing the topic", () async {
    final DebateController debate = _controller([
      _stances,
      "Cats are clean.",
      "Dogs are loyal.",
      "Cats need no walks at night.",
      "Dogs keep owners fit and active.",
      "Purring calms people down quickly.",
      "Guide dogs change lives for many.",
    ], turns: 2);

    await debate.start("Cats vs dogs");
    await debate.continueDebate();

    expect(debate.turns.length, 4);
    expect(debate.turns[2].side, DebateSide.a);
  });

  test("ends when a side repeats itself", () async {
    final DebateController debate = _controller([
      _stances,
      "Cats are quiet and clean pets.",
      "Dogs are loyal friends always.",
      "Cats are clean and quiet pets!",
    ]);

    await debate.start("Cats vs dogs");

    expect(debate.status, DebateStatus.finished);
    expect(debate.notice, contains("repeating"));
  });

  test("speaks each turn when speech is on", () async {
    final _RecordingSpeaker speaker = _RecordingSpeaker();
    final DebateController debate = _controller(
      [_stances, "Cats are clean.", "Dogs are loyal."],
      speaker: speaker,
      turns: 2,
    )..toggleSpeech();

    await debate.start("Cats vs dogs");

    expect(speaker.spoken, ["Cats are clean.", "Dogs are loyal."]);
  });

  test("retries a turn once when the model returns no text", () async {
    final DebateController debate = _controller([
      _stances,
      "",
      "Cats are clean.",
    ], turns: 1);

    await debate.start("Cats vs dogs");

    expect(debate.turns.single.text, "Cats are clean.");
    expect(debate.notice, isNull);
  });

  test("a refused topic ends with the refusal notice", () async {
    final DebateController debate = _controller(["Pick a different topic."]);

    await debate.start("something bad");

    expect(debate.status, DebateStatus.failed);
    expect(debate.turns, isEmpty);
    expect(debate.notice, "Pick a different topic.");
  });

  test("an endpoint error fails the debate with its message", () async {
    final DebateController debate = DebateController(
      source: _Source(
        () => SideModels(
          a: _FailingModel(),
          b: _FailingModel(),
          labelA: "m",
          labelB: "m",
        ),
      ),
    );

    await debate.start("Cats vs dogs");

    expect(debate.status, DebateStatus.failed);
    expect(debate.notice, "The API key was rejected.");
  });

  test("stop keeps what was said and allows continuing", () async {
    final DebateController debate = _controller([
      _stances,
      "Cats are clean.",
      "Dogs are loyal.",
      "Cats need no walks.",
    ]);
    debate.addListener(() {
      if (debate.turns.length == 2 && debate.turns.last.text.isNotEmpty) {
        debate.stop();
      }
    });

    await debate.start("Cats vs dogs");

    expect(debate.status, DebateStatus.stopped);
    expect(debate.turns.length, 2);
    expect(debate.canContinue, isTrue);
  });
}
