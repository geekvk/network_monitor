import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:network_monitor/features/monitor/domain/entities/captured_call.dart';
import 'package:network_monitor/features/monitor/domain/usecases/clear_calls.dart';
import 'package:network_monitor/features/monitor/domain/usecases/get_call_by_id.dart';
import 'package:network_monitor/features/monitor/domain/usecases/watch_calls.dart';
import 'package:network_monitor/features/monitor/presentation/pages/call_not_found_screen.dart';
import 'package:network_monitor/features/monitor/presentation/pages/populated_screen.dart';
import 'package:network_monitor/features/monitor/presentation/pages/service_screen.dart';
import 'package:network_monitor/features/monitor/presentation/viewmodels/call_detail_view_model.dart';
import 'package:network_monitor/features/monitor/presentation/viewmodels/monitor_view_model.dart';
import 'package:network_monitor/features/monitor/presentation/widgets/nm_call_detail.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';

/// The app's single GoRouter instance.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.monitor,
  routes: [
    GoRoute(
      path: AppRoutes.monitor,
      name: AppRoutes.monitorName,
      builder: (context, state) => ChangeNotifierProvider(
        create: (c) => MonitorViewModel(
          watchCalls: c.read<WatchCalls>(),
          clearCalls: c.read<ClearCalls>(),
        ),
        child: const PopulatedScreen(),
      ),
      routes: [
        // /service/:callId?tab=headers&direction=request
        GoRoute(
          path: AppRoutes.service,
          name: AppRoutes.serviceName,
          builder: (context, state) {
            final params = state.uri.queryParameters;
            final initialTab = _parseEnum(
              NmDetailTab.values,
              params[AppRoutes.tabQuery],
              NmDetailTab.body,
            );
            final initialDirection = _parseEnum(
              NmDetailDirection.values,
              params[AppRoutes.directionQuery],
              NmDetailDirection.response,
            );

            final callId = state.pathParameters[AppRoutes.callIdParam]!;
            return ChangeNotifierProvider(
              key: ValueKey(callId),
              create: (c) => CallDetailViewModel(
                callId: callId,
                getCallById: c.read<GetCallById>(),
                watchCalls: c.read<WatchCalls>(),
              ),
              child: Consumer<CallDetailViewModel>(
                builder: (context, vm, _) {
                  final detail = vm.detail;
                  if (detail == null) return CallNotFoundScreen(callId: callId);
                  return ServiceScreen(
                    detail: detail,
                    initialTab: initialTab,
                    initialDirection: initialDirection,
                  );
                },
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

/// Typed helpers so screens don't build route names and parameters by hand.
extension AppNavigation on BuildContext {
  /// Opens the detail screen for [call], e.g. `context.openService(call, tab: NmDetailTab.headers)`.
  void openService(
    NmCapturedCall call, {
    NmDetailTab? tab,
    NmDetailDirection? direction,
  }) {
    pushNamed(
      AppRoutes.serviceName,
      pathParameters: {AppRoutes.callIdParam: call.id},
      queryParameters: {
        if (tab != null) AppRoutes.tabQuery: tab.name,
        if (direction != null) AppRoutes.directionQuery: direction.name,
      },
    );
  }
}
