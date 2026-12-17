import 'package:ai_vs_ai/models/debate_side.dart';

class DebatePrompts {
  const DebatePrompts._();

  static const maxTokens = 1000;
  static const retryMaxTokens = 3000;
  static const refusal = "Pick a different topic.";
  static const openingRequest = "Make your opening point.";

  static String system({
    required DebateSide side,
    required String topic,
    required String stance,
  }) {
    return """
You are ${side.label} in a debate on: "$topic".
Your stance: $stance. Hold it for the whole debate.
Rules:
- Reply in 1 or 2 short sentences, under 25 words in total.
- Plain words. No lists, no markdown, no emoji, no preamble.
- Answer the opponent's last point directly, then add one new point.
- Never repeat a point already made. Never agree with the opponent. Never say you are an AI.
- Be sharp and fair. No insults, no personal attacks.
- If the topic is hateful, sexual or dangerous, reply only: "$refusal"
""";
  }

  static String stances(String topic) {
    return """
Debate topic: "$topic"
Write two opposing positions on it. Reply with exactly two lines. Line 1 is the position of Side A, line 2 is the position of Side B. Each is a short phrase under 12 words. No labels, no numbering, no other text.
If the topic is hateful, sexual or dangerous, reply only: "$refusal"
""";
  }
}
