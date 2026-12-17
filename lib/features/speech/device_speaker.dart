import 'package:ai_vs_ai/features/speech/speaker.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:flutter_tts/flutter_tts.dart';

class DeviceSpeaker implements Speaker {
  final FlutterTts _tts = FlutterTts();
  Future<Map<DebateSide, Map<String, String>>>? _voices;

  @override
  Future<bool> isAvailable() async {
    try {
      return (await _voicesBySide()).isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> speak(DebateSide side, String text) async {
    try {
      final Map<String, String>? voice = (await _voicesBySide())[side];
      await _tts.awaitSpeakCompletion(true);
      if (voice != null) await _tts.setVoice(voice);
      await _tts.setPitch(side == DebateSide.a ? 1.1 : 0.85);
      await _tts.setSpeechRate(0.5);
      await _tts.speak(text);
    } on Object {
      return;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      return;
    }
  }

  Future<Map<DebateSide, Map<String, String>>> _voicesBySide() {
    return _voices ??= _loadVoices();
  }

  Future<Map<DebateSide, Map<String, String>>> _loadVoices() async {
    final List<dynamic> all = await _tts.getVoices as List<dynamic>? ?? [];
    final List<Map<String, String>> english = [
      for (final dynamic voice in all)
        if (voice is Map &&
            (voice["locale"]?.toString().toLowerCase().startsWith("en") ??
                false))
          {
            "name": voice["name"].toString(),
            "locale": voice["locale"].toString(),
          },
    ];
    if (english.isEmpty) return {};
    return {
      DebateSide.a: english.first,
      DebateSide.b: english.length > 1 ? english[1] : english.first,
    };
  }
}
