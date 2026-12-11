import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:network_monitor/features/monitor/presentation/pages/populated_screen.dart';
import 'package:network_monitor/features/monitor/presentation/pages/service_screen.dart';
import 'package:network_monitor/features/monitor/presentation/widgets/nm_call_detail.dart';
import 'package:network_monitor/features/monitor/presentation/widgets/nm_captured_call.dart';

import 'app_routes.dart';

/// The app's single GoRouter instance.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.monitor,
  routes: [
    GoRoute(
      path: AppRoutes.monitor,
      name: AppRoutes.monitorName,
      builder: (context, state) => const PopulatedScreen(),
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

            // `extra` is the call tapped in the list. It is lost on a deep link or
            // web refresh; then ServiceScreen falls back to its sample detail.
            // TODO: look the call up by state.pathParameters[AppRoutes.callIdParam]
            // once a repository exists.
            final detail = switch (state.extra) {
              final NmCallDetailData d => d,
              final NmCapturedCall c => NmCallDetailData.fromCapturedCall(c),
              _ => null,
            };

            return detail == null
                ? ServiceScreen(
                    initialTab: initialTab,
                    initialDirection: initialDirection,
                  )
                : ServiceScreen(
                    detail: detail,
                    initialTab: initialTab,
                    initialDirection: initialDirection,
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
      extra: call,
    );
  }
}
