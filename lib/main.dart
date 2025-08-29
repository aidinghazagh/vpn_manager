import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vpn_manager/screens/configs_screen.dart';

import 'controllers/vpn_controller.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VpnController()),
      ],
      child: const MyApp(),
    ),
  );
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/configs',
          builder: (context, state) => const ConfigsPage(),
        ),
      ],
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VpnController()),
      ],
      child: MaterialApp.router(
        title: 'VPN Manager',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        routerConfig: router,
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vpn = context.watch<VpnController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('VPN Manager'),
        actions: [
          IconButton(
            tooltip: 'Configs',
            onPressed: () => context.push('/configs'),
            icon: const Icon(Icons.list),
          ),
        ],
      ),
      body: Center(
        child: FilledButton.tonal(
          onPressed: () => context.read<VpnController>().toggle(),
          child: Text(vpn.connected ? 'Disconnect' : 'Connect'),
        ),
      ),
    );
  }
}