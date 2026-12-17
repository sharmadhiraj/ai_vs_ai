import 'dart:convert';

import 'package:ai_vs_ai/data/sse_parser.dart';
import 'package:ai_vs_ai/models/chat_message.dart';
import 'package:ai_vs_ai/models/provider_config.dart';
import 'package:http/http.dart' as http;

class LlmException implements Exception {
  const LlmException(this.message, {this.isRetryable = false, this.retryAfter});

  final String message;
  final bool isRetryable;
  final Duration? retryAfter;

  @override
  String toString() => message;
}

abstract interface class ChatModel {
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens});
}

class LlmClient implements ChatModel {
  LlmClient(this.config, {http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  static const _timeout = Duration(seconds: 30);
  static const _unreachableMessage =
      "Could not reach the endpoint. Check the URL and your connection.";

  final ProviderConfig config;
  final http.Client _http;

  Future<String> complete(List<ChatMessage> messages, {int? maxTokens}) async {
    final http.Response response;
    try {
      response = await _http
          .post(
            config.chatCompletionsUri,
            headers: _headers,
            body: _buildBody(messages, stream: false, maxTokens: maxTokens),
          )
          .timeout(_timeout);
    } on Exception {
      throw const LlmException(_unreachableMessage, isRetryable: true);
    }
    if (response.statusCode != 200) {
      throw _failure(response.statusCode, response.headers);
    }
    return _readReply(response.body);
  }

  @override
  Stream<String> stream(List<ChatMessage> messages, {int? maxTokens}) async* {
    final http.StreamedResponse response;
    try {
      final request = http.Request("POST", config.chatCompletionsUri)
        ..headers.addAll(_headers)
        ..body = _buildBody(messages, stream: true, maxTokens: maxTokens);
      response = await _http.send(request).timeout(_timeout);
    } on Exception {
      throw const LlmException(_unreachableMessage, isRetryable: true);
    }
    if (response.statusCode != 200) {
      throw _failure(response.statusCode, response.headers);
    }
    try {
      await for (final String data in parseSseData(response.stream)) {
        final String? text = _readDeltaText(data);
        if (text != null && text.isNotEmpty) yield text;
      }
    } on http.ClientException {
      throw const LlmException(_unreachableMessage, isRetryable: true);
    }
  }

  Map<String, String> get _headers => {
    "Authorization": "Bearer ${config.apiKey}",
    "Content-Type": "application/json",
  };

  String _buildBody(
    List<ChatMessage> messages, {
    required bool stream,
    int? maxTokens,
  }) {
    return jsonEncode({
      "model": config.model,
      "messages": messages,
      if (stream) "stream": true,
      "max_tokens": ?maxTokens,
    });
  }

  String? _readDeltaText(String data) {
    try {
      final json = jsonDecode(data) as Map<String, dynamic>;
      final choices = json["choices"] as List<dynamic>;
      if (choices.isEmpty) return null;
      final choice = choices.first as Map<String, dynamic>;
      final delta = choice["delta"] as Map<String, dynamic>?;
      return delta?["content"] as String?;
    } on Object {
      return null;
    }
  }

  String _readReply(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final choices = json["choices"] as List<dynamic>;
      final Map<String, dynamic> choice = choices.first as Map<String, dynamic>;
      final Map<String, dynamic> message =
          choice["message"] as Map<String, dynamic>;
      return (message["content"] as String).trim();
    } on Object {
      throw const LlmException("The endpoint returned an unexpected response.");
    }
  }

  LlmException _failure(int statusCode, Map<String, String> headers) {
    final int? retryAfterSeconds = int.tryParse(headers["retry-after"] ?? "");
    return LlmException(
      _describeFailure(statusCode),
      isRetryable: statusCode == 429 || statusCode >= 500,
      retryAfter: retryAfterSeconds == null
          ? null
          : Duration(seconds: retryAfterSeconds),
    );
  }

  String _describeFailure(int statusCode) {
    return switch (statusCode) {
      401 || 403 => "The API key was rejected.",
      404 => "Endpoint or model not found. Check the base URL and model name.",
      429 => "Rate limit reached. Wait a moment and try again.",
      >= 500 => "The AI service is having problems ($statusCode).",
      _ => "The endpoint returned an error ($statusCode).",
    };
  }
}
