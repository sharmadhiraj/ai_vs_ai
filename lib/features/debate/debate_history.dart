import 'package:ai_vs_ai/features/debate/debate_prompts.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/debate_turn.dart';

class DebateHistory {
  const DebateHistory._();

  static List<ChatMessage> messagesFor({
    required DebateSide side,
    required String systemPrompt,
    required List<DebateTurn> turns,
  }) {
    return [
      ChatMessage(role: ChatRole.system, content: systemPrompt),
      if (side == DebateSide.a)
        const ChatMessage(
          role: ChatRole.user,
          content: DebatePrompts.openingRequest,
        ),
      for (final DebateTurn turn in turns)
        ChatMessage(
          role: turn.side == side ? ChatRole.assistant : ChatRole.user,
          content: turn.text,
        ),
    ];
  }
}
