import 'package:ai_vs_ai/models/provider_config.dart';

class EnvDefaults {
  const EnvDefaults._();

  static const _baseUrl = String.fromEnvironment("LLM_BASE_URL");
  static const _apiKey = String.fromEnvironment("LLM_API_KEY");
  static const _model = String.fromEnvironment("LLM_MODEL");

  static ProviderConfig? get config {
    const fromEnv = ProviderConfig(
      baseUrl: _baseUrl,
      apiKey: _apiKey,
      model: _model,
    );
    return fromEnv.isComplete ? fromEnv : null;
  }
}
