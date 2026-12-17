import 'package:ai_vs_ai/data/side_models.dart';
import 'package:ai_vs_ai/data/side_models_source.dart';
import 'package:ai_vs_ai/features/debate/debate_screen.dart';
import 'package:ai_vs_ai/features/demo/demo_models.dart';
import 'package:ai_vs_ai/features/demo/demo_script.dart';
import 'package:ai_vs_ai/features/demo/scripted_chat_model.dart';
import 'package:ai_vs_ai/features/speech/speaker.dart';
import 'package:ai_vs_ai/widgets/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Source implements SideModelsSource {
  const _Source(this._create);

  final SideModels Function() _create;

  @override
  Future<SideModels> load() async => _create();
}

SideModels _fastDemo() {
  final ScriptedChatModel model = ScriptedChatModel(
    DemoScript.replies,
    wordDelay: Duration.zero,
  );
  return SideModels(
    a: model,
    b: model,
    labelA: "demo",
    labelB: "demo",
    isDemo: true,
  );
}

Future<void> _pump(WidgetTester tester, SideModels Function() create) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.5)),
        child: child!,
      ),
      home: DebateScreen(
        source: _Source(create),
        speaker: const SilentSpeaker(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("demo debate plays on a 320 dp screen with large text", (
    tester,
  ) async {
    await _pump(tester, _fastDemo);

    expect(find.textContaining("Demo: a scripted debate"), findsOneWidget);
    await tester.tap(find.text("Start debate"));
    await tester.pumpAndSettle();

    expect(find.textContaining("Calm is fine until"), findsOneWidget);
    expect(find.text("Continue"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("a real endpoint shows topic suggestions and no demo banner", (
    tester,
  ) async {
    await _pump(tester, () {
      final SideModels demo = DemoModels.create();
      return SideModels(a: demo.a, b: demo.b, labelA: "m1", labelB: "m2");
    });

    expect(find.textContaining("Demo: a scripted debate"), findsNothing);
    expect(find.text("Cats vs dogs"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
