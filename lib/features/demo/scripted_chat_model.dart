import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/models/chat_message.dart';

class ScriptedChatModel implements ChatModel {
  ScriptedChatModel(
    this._replies, {
    this.wordDelay = const Duration(milliseconds: 40),
  });

  final List<String> _replies;
  final Duration wordDelay;
  int _next = 0;

  @override
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens}) async* {
    if (_next >= _replies.length) {
      throw const LlmException(
        "The demo debate is over. Add an endpoint in settings to debate any topic.",
      );
    }
    final List<String> words = _replies[_next++].split(" ");
    for (int i = 0; i < words.length; i++) {
      await Future<void>.delayed(wordDelay);
      yield i == 0 ? words[i] : " ${words[i]}";
    }
  }
}
