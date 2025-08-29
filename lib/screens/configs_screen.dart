import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/vpn_controller.dart';
import '../helpers/v2ray_config.dart';

class ConfigsPage extends StatelessWidget {
  const ConfigsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<VpnController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("VPN Configs"),
        actions: [
          if (vpn.current != null)
            IconButton(
              icon: const Icon(Icons.wifi_protected_setup),
              tooltip: "Reconnect",
              onPressed: () {
                vpn.reconnect();
              },
            ),
        ],
      ),
      body: vpn.configs.isEmpty
          ? const Center(
        child: Text("No configs yet. Add one with +"),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(12),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemCount: vpn.configs.length,
        itemBuilder: (context, index) {
          final cfg = vpn.configs[index];

          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 3,
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Icon(
                vpn.current?.id == cfg.id
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                color: vpn.current?.id == cfg.id
                    ? Colors.green
                    : Colors.grey,
              ),
              title: Text(
                "Config ${cfg.id}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                _extractReadableInfo(cfg),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                vpn.selectConfig(cfg);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Selected config ${cfg.id}"),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Delete Config"),
                      content: const Text(
                          "Are you sure you want to delete this config?"),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    vpn.removeConfig(cfg.id);
                  }
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final ctrl = TextEditingController();
          final result = await showDialog<String>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Add Config'),
              content: TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  hintText: 'Paste V2Ray/SS link or JSON here',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Save'),
                  onPressed: () => Navigator.pop(context, ctrl.text),
                ),
              ],
            ),
          );
          if (result != null && result.trim().isNotEmpty) {
            await context.read<VpnController>().addConfig(result, context);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Config"),
      ),
    );
  }

  String _extractReadableInfo(V2rayConfig cfg) {
    try {
      if (cfg.config.contains('@')) {
        // For ss:// or v2ray:// URLs
        final parts = cfg.config.split('@');
        if (parts.length > 1) {
          final hostPart = parts.last.split(':').first;
          return "Server: $hostPart";
        }
      }
      return cfg.config.length > 40
          ? cfg.config.substring(0, 40) + "..."
          : cfg.config;
    } catch (_) {
      return "Unknown config";
    }
  }
}