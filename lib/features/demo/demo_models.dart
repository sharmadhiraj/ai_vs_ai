import 'package:ai_vs_ai/data/side_models.dart';
import 'package:ai_vs_ai/features/demo/demo_script.dart';
import 'package:ai_vs_ai/features/demo/scripted_chat_model.dart';

class DemoModels {
  const DemoModels._();

  static SideModels create() {
    final script = ScriptedChatModel(DemoScript.replies);
    return SideModels(
      a: script,
      b: script,
      labelA: "demo",
      labelB: "demo",
      isDemo: true,
    );
  }
}
