import 'package:ai_vs_ai/models/debate_side.dart';

abstract interface class Speaker {
  Future<bool> isAvailable();

  Future<void> speak(DebateSide side, String text);

  Future<void> stop();
}

class SilentSpeaker implements Speaker {
  const SilentSpeaker();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<void> speak(DebateSide side, String text) async {}

  @override
  Future<void> stop() async {}
}
