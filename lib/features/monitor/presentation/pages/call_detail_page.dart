import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme_scope.dart';
import '../../domain/usecases/get_call_by_id.dart';
import '../../domain/usecases/watch_calls.dart';
import '../viewmodels/call_detail_view_model.dart';
import '../widgets/nm_call_detail.dart';
import 'call_not_found_screen.dart';
import 'monitor_providers.dart';
import 'service_screen.dart';

/// The detail route for one call: providers + view model + screen.
class CallDetailPage extends StatelessWidget {
  const CallDetailPage({
    super.key,
    required this.callId,
    this.initialTab = NmDetailTab.body,
    this.initialDirection = NmDetailDirection.response,
  });

  final String callId;
  final NmDetailTab initialTab;
  final NmDetailDirection initialDirection;

  /// Pushes the detail screen with a plain Navigator, so it works in any host
  /// app whatever router that app uses.
  static Future<void> open(
    BuildContext context,
    String callId, {
    NmDetailTab initialTab = NmDetailTab.body,
    NmDetailDirection initialDirection = NmDetailDirection.response,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CallDetailPage(
          callId: callId,
          initialTab: initialTab,
          initialDirection: initialDirection,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Theme at page level so the screen's own context reads the monitor
    // theme, not the host app's.
    return MonitorProviders(
      child: NmThemeScope(
        child: ChangeNotifierProvider(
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
        ),
      ),
    );
  }
}
