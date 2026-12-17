import 'package:ai_vs_ai/models/debate_side.dart';

class DebateTurn {
  const DebateTurn({required this.side, required this.text});

  final DebateSide side;
  final String text;
}
