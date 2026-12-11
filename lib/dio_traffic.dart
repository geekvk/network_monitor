/// Network monitor for Dio: captures requests and shows them in-app.
///
/// ```dart
/// import 'package:dio_traffic/dio_traffic.dart';
///
/// dio.interceptors.add(NetworkMonitor.interceptor);
/// NetworkMonitor.open(context);
/// ```
library;

export 'features/monitor/network_monitor.dart' show NetworkMonitor;
export 'features/monitor/presentation/pages/network_monitor_page.dart' show NetworkMonitorPage;
