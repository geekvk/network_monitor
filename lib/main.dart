import 'package:flutter/material.dart';
import 'package:network_monitor/core/di/injection.dart';
import 'package:network_monitor/core/routes/app_router.dart';
import 'package:network_monitor/core/theme/theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: Injection.providers,
      child: const NetworkMonitorApp(),
    ),
  );
}

class NetworkMonitorApp extends StatelessWidget {
  const NetworkMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Network Monitor',
      debugShowCheckedModeBanner: false,
      theme: NmTheme.dark,
      darkTheme: NmTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: appRouter,
    );
  }
}
