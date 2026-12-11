import 'package:go_router/go_router.dart';
import 'package:network_monitor/features/monitor/presentation/pages/call_detail_page.dart';
import 'package:network_monitor/features/monitor/presentation/pages/network_monitor_page.dart';
import 'package:network_monitor/features/monitor/presentation/widgets/nm_call_detail.dart';

import 'app_routes.dart';

/// Router for running this project as a standalone app (main.dart).
/// Host apps don't use it: they open the monitor with `NetworkMonitor.open`.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.monitor,
  routes: [
    GoRoute(
      path: AppRoutes.monitor,
      name: AppRoutes.monitorName,
      builder: (context, state) => const NetworkMonitorPage(),
      routes: [
        // Deep link: /service/:callId?tab=headers&direction=request
        GoRoute(
          path: AppRoutes.service,
          name: AppRoutes.serviceName,
          builder: (context, state) {
            final params = state.uri.queryParameters;
            return CallDetailPage(
              callId: state.pathParameters[AppRoutes.callIdParam]!,
              initialTab: _parseEnum(NmDetailTab.values, params[AppRoutes.tabQuery], NmDetailTab.body),
              initialDirection: _parseEnum(
                NmDetailDirection.values,
                params[AppRoutes.directionQuery],
                NmDetailDirection.response,
              ),
            );
          },
        ),
      ],
    ),
  ],
);

T _parseEnum<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
