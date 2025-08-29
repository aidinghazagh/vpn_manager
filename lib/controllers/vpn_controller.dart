import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vpn_manager/helpers/v2ray_config.dart';
import 'package:vpn_manager/helpers/config_storage.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

class VpnController extends ChangeNotifier {
  final _storage = ConfigStorage();

  bool _connected = false;
  bool get connected => _connected;

  List<V2rayConfig> _configs = [];
  List<V2rayConfig> get configs => _configs;

  final FlutterV2ray _vpn = FlutterV2ray(onStatusChanged: (V2RayStatus status) {
    if (kDebugMode) print("V2Ray status: $status");
  });
  V2rayConfig? _current;
  V2rayConfig? get current => _current;

  VpnController() {
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    _configs = await _storage.loadConfigs();
    notifyListeners();
  }

  Future<void> addConfig(String input, BuildContext context) async {
    try {
      // Attempt to parse the user input as a V2Ray link
      final parsed = FlutterV2ray.parseFromURL(input);

      // Get full JSON configuration
      final jsonConfig = parsed.getFullConfiguration();

      // Save the config
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final cfg = V2rayConfig(id: id, config: jsonConfig);
      _configs.add(cfg);
      await _storage.saveConfig(cfg);
      notifyListeners();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Config added successfully')),
      );
    } catch (e) {
      if (kDebugMode) print('Config parse error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or unsupported config')),
      );
    }
  }



  Future<void> removeConfig(String id) async {
    _configs.removeWhere((c) => c.id == id);
    await _storage.deleteConfig(id);
    // if deleted config was selected, unset it
    if (_current?.id == id) {
      _current = null;
      _connected = false;
      await _vpn.stopV2Ray();
    }
    notifyListeners();
  }

  void selectConfig(V2rayConfig cfg) {
    _current = cfg;
    notifyListeners();
  }

  Future<void> connect() async {
    if (_current == null) return;
    try {
      if (_current!.config.isEmpty) {
        if (kDebugMode) print("Config is empty!");
        return;
      }
      await _vpn.startV2Ray(config: _current!.config, remark: '');
      _connected = true;
    } catch (e) {
      if (kDebugMode) {
        print("VPN connect error: $e");
      }
      _connected = false;
    }
    notifyListeners();
  }

  Future<void> disconnect() async {
    try {
      await _vpn.stopV2Ray();
    } catch (e) {
      if (kDebugMode) {
        print("VPN disconnect error: $e");
      }
    }
    _connected = false;
    notifyListeners();
  }
  Future<void> reconnect() async {
    if (_connected) {
      await disconnect();
    }
    await connect();
  }

  Future<void> toggle() async {
    if (_connected) {
      await disconnect();
    } else {
      await connect();
    }
  }
}
