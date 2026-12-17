import 'dart:convert';

import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/provider_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _config = ProviderConfig(
  baseUrl: "https://example.test/v1",
  apiKey: "key",
  model: "m",
);
const _messages = [ChatMessage(role: ChatRole.user, content: "hi")];

http.StreamedResponse _sse(List<String> chunks, {int status = 200}) {
  return http.StreamedResponse(
    Stream.fromIterable(chunks.map(utf8.encode)),
    status,
    headers: {"content-type": "text/event-stream"},
  );
}

String _delta(String text) =>
    "data: ${jsonEncode({
      "choices": [
        {
          "delta": {"content": text},
        },
      ],
    })}\n\n";

void main() {
  test("streams text deltas and sends model, key and max_tokens", () async {
    late http.BaseRequest sent;
    late String body;
    final client = MockClient.streaming((request, bodyStream) async {
      sent = request;
      body = await bodyStream.bytesToString();
      return _sse([_delta("Hel"), _delta("lo"), "data: [DONE]\n\n"]);
    });

    final List<String> deltas = await LlmClient(
      _config,
      httpClient: client,
    ).stream(_messages, maxTokens: 80).toList();

    expect(deltas, ["Hel", "lo"]);
    expect(sent.headers["Authorization"], "Bearer key");
    final json = jsonDecode(body) as Map<String, dynamic>;
    expect(json["model"], "m");
    expect(json["max_tokens"], 80);
    expect(json["stream"], true);
  });

  test("maps a 429 to a retryable error with Retry-After", () async {
    final client = MockClient.streaming(
      (_, _) async => http.StreamedResponse(
        const Stream.empty(),
        429,
        headers: {"retry-after": "3"},
      ),
    );

    final Future<List<String>> run = LlmClient(
      _config,
      httpClient: client,
    ).stream(_messages).toList();

    await expectLater(
      run,
      throwsA(
        isA<LlmException>()
            .having((e) => e.isRetryable, "isRetryable", true)
            .having(
              (e) => e.retryAfter,
              "retryAfter",
              const Duration(seconds: 3),
            ),
      ),
    );
  });

  test("a rejected key is not retryable", () async {
    final client = MockClient.streaming(
      (_, _) async => http.StreamedResponse(const Stream.empty(), 401),
    );

    final Future<List<String>> run = LlmClient(
      _config,
      httpClient: client,
    ).stream(_messages).toList();

    await expectLater(
      run,
      throwsA(isA<LlmException>().having((e) => e.isRetryable, "retry", false)),
    );
  });
}
