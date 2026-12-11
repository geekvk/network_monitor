import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/theme_scope.dart';
import '../../domain/usecases/clear_calls.dart';
import '../../domain/usecases/watch_calls.dart';
import '../viewmodels/monitor_view_model.dart';
import 'monitor_providers.dart';
import 'populated_screen.dart';

/// The monitor's list route: providers + view model + screen.
class NetworkMonitorPage extends StatelessWidget {
  const NetworkMonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme at page level so the screen's own context reads the monitor
    // theme, not the host app's.
    return MonitorProviders(
      child: NmThemeScope(
        child: ChangeNotifierProvider(
          create: (c) => MonitorViewModel(
            watchCalls: c.read<WatchCalls>(),
            clearCalls: c.read<ClearCalls>(),
          ),
          child: const PopulatedScreen(),
        ),
      ),
    );
  }
}
