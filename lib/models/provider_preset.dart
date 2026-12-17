class ProviderPreset {
  const ProviderPreset({
    required this.name,
    required this.baseUrl,
    required this.model,
    this.keyUrl,
  });

  final String name;
  final String baseUrl;
  final String model;
  final String? keyUrl;
}
