import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/data/resilient_chat_model.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:flutter_test/flutter_test.dart';

class _ScriptedModel implements ChatModel {
  _ScriptedModel(this._attempts);

  final List<Object> _attempts;
  int calls = 0;

  @override
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens}) async* {
    final Object next = _attempts[calls++];
    if (next is LlmException) throw next;
    if (next is _FailsAfterText) {
      yield "partial";
      throw next.error;
    }
    yield next as String;
  }
}

class _FailsAfterText {
  const _FailsAfterText(this.error);

  final LlmException error;
}

const _retryable = LlmException("busy", isRetryable: true);
const _fatal = LlmException("bad key");

ResilientChatModel _model(ChatModel model, {List<Duration>? delays}) =>
    ResilientChatModel(model, wait: (duration) async => delays?.add(duration));

void main() {
  test("retries a retryable failure", () async {
    final _ScriptedModel inner = _ScriptedModel([_retryable, "ok"]);

    expect(await _model(inner).stream(const []).toList(), ["ok"]);
    expect(inner.calls, 2);
  });

  test("backs off exponentially between attempts", () async {
    final List<Duration> delays = [];
    final _ScriptedModel inner = _ScriptedModel([_retryable, _retryable, "ok"]);

    await _model(inner, delays: delays).stream(const []).toList();

    expect(delays, [
      const Duration(milliseconds: 600),
      const Duration(milliseconds: 1200),
    ]);
  });

  test("does not retry a fatal failure", () async {
    final _ScriptedModel inner = _ScriptedModel([_fatal, "ok"]);

    await expectLater(_model(inner).stream(const []).toList(), throwsA(_fatal));
    expect(inner.calls, 1);
  });

  test("gives up after the last attempt", () async {
    final _ScriptedModel inner = _ScriptedModel([
      _retryable,
      _retryable,
      _retryable,
    ]);

    await expectLater(
      _model(inner).stream(const []).toList(),
      throwsA(_retryable),
    );
    expect(inner.calls, 3);
  });

  test("never retries once text has started streaming", () async {
    final _ScriptedModel inner = _ScriptedModel([
      const _FailsAfterText(_retryable),
      "ok",
    ]);

    await expectLater(
      _model(inner).stream(const []).toList(),
      throwsA(_retryable),
    );
    expect(inner.calls, 1);
  });
}
