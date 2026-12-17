import 'package:ai_vs_ai/models/provider_preset.dart';

const providerPresets = [
  ProviderPreset(
    name: "Groq",
    baseUrl: "https://api.groq.com/openai/v1",
    model: "openai/gpt-oss-20b",
    keyUrl: "https://console.groq.com/keys",
  ),
  ProviderPreset(
    name: "Gemini",
    baseUrl: "https://generativelanguage.googleapis.com/v1beta/openai",
    model: "gemini-2.5-flash",
    keyUrl: "https://aistudio.google.com/apikey",
  ),
  ProviderPreset(
    name: "OpenRouter",
    baseUrl: "https://openrouter.ai/api/v1",
    model: "meta-llama/llama-3.3-70b-instruct:free",
    keyUrl: "https://openrouter.ai/keys",
  ),
  ProviderPreset(
    name: "Ollama (LAN)",
    baseUrl: "http://192.168.1.10:11434/v1",
    model: "llama3.2",
  ),
];
