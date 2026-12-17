import 'package:ai_vs_ai/data/llm_client.dart';
import 'package:ai_vs_ai/data/resilient_chat_model.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/provider_config.dart';

class SideModels {
  const SideModels({
    required this.a,
    required this.b,
    required this.labelA,
    required this.labelB,
    this.isDemo = false,
  });

  factory SideModels.fromConfigs(ProviderConfig a, ProviderConfig b) {
    return SideModels(
      a: ResilientChatModel(LlmClient(a)),
      b: ResilientChatModel(LlmClient(b)),
      labelA: a.model,
      labelB: b.model,
    );
  }

  final ChatModel a;
  final ChatModel b;
  final String labelA;
  final String labelB;
  final bool isDemo;

  ChatModel modelOf(DebateSide side) => side == DebateSide.a ? a : b;

  String labelOf(DebateSide side) => side == DebateSide.a ? labelA : labelB;
}
