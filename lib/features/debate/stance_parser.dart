import 'package:ai_vs_ai/features/debate/debate_prompts.dart';
import 'package:ai_vs_ai/models/debate_stances.dart';

class StanceParser {
  const StanceParser._();

  static final _prefix = RegExp(
    r"^(side\s*[ab]|[ab12])\s*[:.)\-]\s*",
    caseSensitive: false,
  );

  static bool isRefusal(String text) {
    return text.toLowerCase().contains(DebatePrompts.refusal.toLowerCase());
  }

  static DebateStances parse(String reply) {
    final List<String> lines = reply
        .split("\n")
        .map(
          (line) => line.replaceAll("*", "").trim().replaceFirst(_prefix, ""),
        )
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length < 2) return DebateStances.fallback;
    return DebateStances(a: lines[0], b: lines[1]);
  }
}
