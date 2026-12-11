import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/monitor/data/datasources/monitor_store.dart';
import '../../features/monitor/data/repositories/monitor_repository_impl.dart';
import '../../features/monitor/domain/repositories/monitor_repository.dart';
import '../../features/monitor/domain/usecases/clear_calls.dart';
import '../../features/monitor/domain/usecases/get_call_by_id.dart';
import '../../features/monitor/domain/usecases/save_call.dart';
import '../../features/monitor/domain/usecases/watch_calls.dart';

/// App-wide dependencies, provided above MaterialApp in main.dart.
/// Read them with `context.read<WatchCalls>()` and so on.
abstract final class Injection {
  static List<SingleChildWidget> get providers => [
        // Data
        Provider<MonitorRepository>(
          create: (_) => MonitorRepositoryImpl(MonitorStore()),
        ),
        // Use cases
        Provider<WatchCalls>(create: (c) => WatchCalls(c.read<MonitorRepository>())),
        Provider<GetCallById>(create: (c) => GetCallById(c.read<MonitorRepository>())),
        Provider<SaveCall>(create: (c) => SaveCall(c.read<MonitorRepository>())),
        Provider<ClearCalls>(create: (c) => ClearCalls(c.read<MonitorRepository>())),
      ];
}
