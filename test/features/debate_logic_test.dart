import 'package:ai_vs_ai/features/debate/debate_history.dart';
import 'package:ai_vs_ai/features/debate/reply_cleaner.dart';
import 'package:ai_vs_ai/features/debate/repeat_detector.dart';
import 'package:ai_vs_ai/features/debate/stance_parser.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/debate_stances.dart';
import 'package:ai_vs_ai/models/debate_turn.dart';
import 'package:flutter_test/flutter_test.dart';

const _turns = [
  DebateTurn(side: DebateSide.a, text: "A1"),
  DebateTurn(side: DebateSide.b, text: "B1"),
];

List<String> _roles(List<ChatMessage> messages) =>
    messages.map((m) => m.role.name).toList();

void main() {
  group("DebateHistory", () {
    test("side A opens with a request, then alternates", () {
      final List<ChatMessage> messages = DebateHistory.messagesFor(
        side: DebateSide.a,
        systemPrompt: "sys",
        turns: _turns,
      );

      expect(_roles(messages), ["system", "user", "assistant", "user"]);
      expect(messages.last.content, "B1");
    });

    test("side B sees the opponent as the user and ends on a user turn", () {
      final List<ChatMessage> messages = DebateHistory.messagesFor(
        side: DebateSide.b,
        systemPrompt: "sys",
        turns: _turns.take(1).toList(),
      );

      expect(_roles(messages), ["system", "user"]);
      expect(messages.last.content, "A1");
    });
  });

  group("ReplyCleaner", () {
    test("strips markdown, side labels and extra whitespace", () {
      expect(
        ReplyCleaner.finish("Side A: **Cats**   are\n clean."),
        "Cats are clean.",
      );
    });

    test("keeps only the first two sentences", () {
      expect(ReplyCleaner.finish("One. Two! Three? Four."), "One. Two!");
    });

    test("keeps text without a final full stop", () {
      expect(ReplyCleaner.finish("Cats are clean"), "Cats are clean");
    });
  });

  group("RepeatDetector", () {
    const earlier = [
      DebateTurn(
        side: DebateSide.a,
        text: "Cats are quiet and clean, so they fit busy lives.",
      ),
    ];

    test("flags a near copy of an earlier turn", () {
      expect(
        RepeatDetector.isRepeat(
          "Cats are clean and quiet, so they fit busy lives!",
          earlier,
        ),
        isTrue,
      );
    });

    test("allows a new point", () {
      expect(
        RepeatDetector.isRepeat(
          "Dogs protect homes and help people with disabilities.",
          earlier,
        ),
        isFalse,
      );
    });
  });

  group("StanceParser", () {
    test("reads two lines and drops labels", () {
      final DebateStances stances = StanceParser.parse(
        "Side A: Cats are better\n2) Dogs are better\n",
      );

      expect(stances.a, "Cats are better");
      expect(stances.b, "Dogs are better");
    });

    test("falls back when the reply is not two lines", () {
      expect(StanceParser.parse("only one line"), DebateStances.fallback);
    });

    test("detects the refusal line", () {
      expect(StanceParser.isRefusal("Pick a different topic."), isTrue);
      expect(StanceParser.isRefusal("Cats are better"), isFalse);
    });
  });
}
