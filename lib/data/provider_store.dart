import 'dart:convert';

import 'package:ai_vs_ai/models/debate_side.dart';
import 'package:ai_vs_ai/models/provider_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProviderStore {
  const ProviderStore();

  static const _storage = FlutterSecureStorage();

  Future<ProviderConfig?> load(DebateSide side) async {
    final String? stored = await _storage.read(key: _keyFor(side));
    if (stored == null) return null;
    return ProviderConfig.fromJson(jsonDecode(stored) as Map<String, dynamic>);
  }

  Future<void> save(DebateSide side, ProviderConfig? config) {
    if (config == null) return _storage.delete(key: _keyFor(side));
    return _storage.write(key: _keyFor(side), value: jsonEncode(config));
  }

  String _keyFor(DebateSide side) => "provider_config_${side.name}";
}
