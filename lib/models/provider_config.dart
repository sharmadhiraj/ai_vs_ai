class ProviderConfig {
  const ProviderConfig({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
  });

  factory ProviderConfig.fromJson(Map<String, dynamic> json) {
    return ProviderConfig(
      baseUrl: json["baseUrl"] as String? ?? "",
      apiKey: json["apiKey"] as String? ?? "",
      model: json["model"] as String? ?? "",
    );
  }

  final String baseUrl;
  final String apiKey;
  final String model;

  bool get isComplete =>
      baseUrl.isNotEmpty && apiKey.isNotEmpty && model.isNotEmpty;

  Uri get chatCompletionsUri {
    final String base = baseUrl.endsWith("/")
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse("$base/chat/completions");
  }

  Map<String, dynamic> toJson() => {
    "baseUrl": baseUrl,
    "apiKey": apiKey,
    "model": model,
  };
}
