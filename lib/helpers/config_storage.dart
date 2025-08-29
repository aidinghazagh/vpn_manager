
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vpn_manager/helpers/v2ray_config.dart';

class ConfigStorage {
  final _storage = const FlutterSecureStorage();

  Future<List<V2rayConfig>> loadConfigs() async {
    final all = await _storage.readAll();
    return all.entries
        .map((e) => V2rayConfig(id: e.key, config: e.value))
        .toList();
  }

  Future<void> saveConfig(V2rayConfig cfg) async {
    await _storage.write(key: cfg.id, value: cfg.config);
  }

  Future<void> deleteConfig(String id) async {
    await _storage.delete(key: id);
  }
}