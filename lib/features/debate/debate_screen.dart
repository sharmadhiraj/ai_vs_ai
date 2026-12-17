import 'package:ai_vs_ai/data/side_models_source.dart';
import 'package:ai_vs_ai/features/debate/debate_controller.dart';
import 'package:ai_vs_ai/features/debate/widgets/debate_bubble.dart';
import 'package:ai_vs_ai/features/debate/widgets/topic_input.dart';
import 'package:ai_vs_ai/features/demo/demo_script.dart';
import 'package:ai_vs_ai/features/settings/settings_screen.dart';
import 'package:ai_vs_ai/features/speech/speaker.dart';
import 'package:ai_vs_ai/models/debate_turn.dart';
import 'package:flutter/material.dart';

class DebateScreen extends StatefulWidget {
  const DebateScreen({required this.source, required this.speaker, super.key});

  final SideModelsSource source;
  final Speaker speaker;

  @override
  State<DebateScreen> createState() => _DebateScreenState();
}

class _DebateScreenState extends State<DebateScreen> {
  late final DebateController _debate = DebateController(
    source: widget.source,
    speaker: widget.speaker,
  );
  final TextEditingController _topic = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _debate.addListener(_scrollToEnd);
    _debate.init().then((_) => _syncDemoTopic());
  }

  @override
  void dispose() {
    _debate
      ..removeListener(_scrollToEnd)
      ..stop()
      ..dispose();
    _topic.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _debate,
      builder: (context, _) => Scaffold(
        appBar: _buildAppBar(),
        body: SafeArea(
          child: Column(
            children: [
              if (_debate.isDemo) _buildDemoBanner(),
              Expanded(child: _buildBody()),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text("AI vs AI"),
      actions: [
        if (_debate.isSpeechAvailable)
          IconButton(
            tooltip: _debate.isSpeechOn ? "Turn speech off" : "Turn speech on",
            icon: Icon(
              _debate.isSpeechOn
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
            onPressed: _debate.toggleSpeech,
          ),
        IconButton(
          tooltip: "Settings",
          icon: const Icon(Icons.tune_rounded),
          onPressed: _debate.isRunning ? null : _openSettings,
        ),
      ],
    );
  }

  Widget _buildDemoBanner() {
    return Semantics(
      label: "Demo mode, a scripted debate",
      child: Container(
        width: double.infinity,
        color: Theme.of(context).colorScheme.secondaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: const Text(
          "Demo: a scripted debate. Open settings and add an endpoint to debate any topic.",
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (!_debate.hasDebate) return _buildTopicPicker();
    final List<DebateTurn> turns = _debate.turns;
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      itemCount: turns.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) return _buildTopicHeader();
        if (index == turns.length + 1) return _buildNotice();
        final DebateTurn turn = turns[index - 1];
        return DebateBubble(turn: turn, modelLabel: _debate.labelOf(turn.side));
      },
    );
  }

  Widget _buildTopicPicker() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TopicInput(
            controller: _topic,
            isEnabled: !_debate.isDemo,
            onSubmitted: _start,
          ),
          const SizedBox(height: 16),
          _buildNotice(),
        ],
      ),
    );
  }

  Widget _buildTopicHeader() {
    return Semantics(
      header: true,
      child: Text(
        _debate.topic,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _buildNotice() {
    final String? notice = _debate.notice;
    if (notice == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        notice,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Expanded(child: _buildMainButton()),
          if (_debate.hasDebate && !_debate.isRunning) ...[
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: "Start a new topic",
              excludeSemantics: true,
              child: OutlinedButton(
                onPressed: _debate.reset,
                child: const Text("New topic"),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMainButton() {
    final (String label, VoidCallback? onPressed) = _mainAction();
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }

  (String, VoidCallback?) _mainAction() {
    if (_debate.isRunning) return ("Stop", _debate.stop);
    if (_debate.canContinue) return ("Continue", _debate.continueDebate);
    return ("Start debate", _start);
  }

  void _start() {
    FocusScope.of(context).unfocus();
    _debate.start(_topic.text);
  }

  Future<void> _openSettings() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
    await _debate.refreshModels();
    _syncDemoTopic();
  }

  void _syncDemoTopic() {
    if (_debate.isDemo) _topic.text = DemoScript.topic;
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }
}
