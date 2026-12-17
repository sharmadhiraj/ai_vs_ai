import 'package:ai_vs_ai/data/side_models_source.dart';
import 'package:ai_vs_ai/features/debate/debate_screen.dart';
import 'package:ai_vs_ai/features/speech/device_speaker.dart';
import 'package:ai_vs_ai/widgets/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(const AiVsAiApp());
}

class AiVsAiApp extends StatelessWidget {
  const AiVsAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "AI vs AI",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: DebateScreen(
        source: const StoredSideModelsSource(),
        speaker: DeviceSpeaker(),
      ),
    );
  }
}
