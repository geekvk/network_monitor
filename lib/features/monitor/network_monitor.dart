import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/di/injection.dart';
import 'data/datasources/network_monitor_interceptor.dart';
import 'presentation/pages/network_monitor_page.dart';

/// Public entry point for host apps.
///
/// ```dart
/// dio.interceptors.add(NetworkMonitor.interceptor);
/// NetworkMonitor.open(context);
/// ```
abstract final class NetworkMonitor {
  /// Add to any Dio instance to capture its traffic. One instance can be
  /// shared by several Dio clients.
  static final Interceptor interceptor = NetworkMonitorInterceptor(Injection.saveCall);

  /// Opens the monitor on top of the current screen.
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NetworkMonitorPage()),
    );
  }

  /// Removes every captured call.
  static void clear() => Injection.clearCalls();
}
