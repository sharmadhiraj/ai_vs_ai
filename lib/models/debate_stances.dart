import 'package:ai_vs_ai/models/debate_side.dart';

class DebateStances {
  const DebateStances({required this.a, required this.b});

  static const fallback = DebateStances(
    a: "Argue in favour of this topic.",
    b: "Argue against this topic.",
  );

  final String a;
  final String b;

  String of(DebateSide side) => side == DebateSide.a ? a : b;
}
