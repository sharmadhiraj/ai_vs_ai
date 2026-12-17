import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/models/chat_message.dart';

typedef RetryDelay = Future<void> Function(Duration duration);

class ResilientChatModel implements ChatModel {
  ResilientChatModel(
    this._model, {
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 600),
    this.maxRetryAfter = const Duration(seconds: 8),
    RetryDelay? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final ChatModel _model;
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxRetryAfter;
  final RetryDelay _wait;

  @override
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens}) async* {
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      bool hasEmitted = false;
      try {
        await for (final String text in _model.stream(
          messages,
          maxTokens: maxTokens,
        )) {
          hasEmitted = true;
          yield text;
        }
        return;
      } on LlmException catch (e) {
        if (hasEmitted || !e.isRetryable || attempt == maxAttempts) rethrow;
        await _wait(_delayFor(e, attempt));
      }
    }
  }

  Duration _delayFor(LlmException error, int attempt) {
    final Duration? requested = error.retryAfter;
    if (requested != null) {
      return requested > maxRetryAfter ? maxRetryAfter : requested;
    }
    return baseDelay * (1 << (attempt - 1));
  }
}
