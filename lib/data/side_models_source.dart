import 'package:ai_vs_ai/data/env_defaults.dart';
import 'package:ai_vs_ai/data/provider_store.dart';
import 'package:ai_vs_ai/data/side_models.dart';
import 'package:ai_vs_ai/features/demo/demo_models.dart';
import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/provider_config.dart';

abstract interface class SideModelsSource {
  Future<SideModels> load();
}

class StoredSideModelsSource implements SideModelsSource {
  const StoredSideModelsSource([this._store = const ProviderStore()]);

  final ProviderStore _store;

  @override
  Future<SideModels> load() async {
    final ProviderConfig? a =
        await _store.load(DebateSide.a) ?? EnvDefaults.config;
    if (a == null || !a.isComplete) return DemoModels.create();
    final ProviderConfig? stored = await _store.load(DebateSide.b);
    final ProviderConfig b = stored != null && stored.isComplete ? stored : a;
    return SideModels.fromConfigs(a, b);
  }
}
