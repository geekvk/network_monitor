import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection.dart';
import '../../domain/usecases/clear_calls.dart';
import '../../domain/usecases/get_call_by_id.dart';
import '../../domain/usecases/save_call.dart';
import '../../domain/usecases/watch_calls.dart';

/// Provides the monitor's use cases to [child]. Every monitor route wraps
/// itself in this, so the host app never has to register anything.
class MonitorProviders extends StatelessWidget {
  const MonitorProviders({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<WatchCalls>.value(value: Injection.watchCalls),
        Provider<GetCallById>.value(value: Injection.getCallById),
        Provider<SaveCall>.value(value: Injection.saveCall),
        Provider<ClearCalls>.value(value: Injection.clearCalls),
      ],
      child: child,
    );
  }
}
