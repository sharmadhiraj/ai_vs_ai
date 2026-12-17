import 'package:ai_vs_ai/models/debate_turn.dart';

class RepeatDetector {
  const RepeatDetector._();

  static const _threshold = 0.6;
  static const _lookback = 2;

  static bool isRepeat(String text, List<DebateTurn> earlierOwnTurns) {
    final Set<String> words = _words(text);
    if (words.isEmpty) return false;
    return earlierOwnTurns.reversed
        .take(_lookback)
        .any((turn) => _similarity(words, _words(turn.text)) >= _threshold);
  }

  static Set<String> _words(String text) {
    return text
        .toLowerCase()
        .split(RegExp("[^a-z0-9']+"))
        .where((word) => word.length > 3)
        .toSet();
  }

  static double _similarity(Set<String> a, Set<String> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final int shared = a.intersection(b).length;
    return shared / (a.length + b.length - shared);
  }
}
