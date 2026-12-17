import 'package:ai_vs_ai/models/provider_config.dart';
import 'package:flutter/material.dart';

class EndpointFields {
  EndpointFields(ProviderConfig? initial)
    : baseUrl = TextEditingController(text: initial?.baseUrl),
      apiKey = TextEditingController(text: initial?.apiKey),
      model = TextEditingController(text: initial?.model);

  final TextEditingController baseUrl;
  final TextEditingController apiKey;
  final TextEditingController model;

  ProviderConfig get config => ProviderConfig(
    baseUrl: baseUrl.text.trim(),
    apiKey: apiKey.text.trim(),
    model: model.text.trim(),
  );

  bool get isEmpty =>
      baseUrl.text.trim().isEmpty &&
      apiKey.text.trim().isEmpty &&
      model.text.trim().isEmpty;

  void dispose() {
    baseUrl.dispose();
    apiKey.dispose();
    model.dispose();
  }
}
