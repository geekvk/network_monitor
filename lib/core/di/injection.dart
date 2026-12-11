import '../../features/monitor/data/datasources/monitor_store.dart';
import '../../features/monitor/data/repositories/monitor_repository_impl.dart';
import '../../features/monitor/domain/repositories/monitor_repository.dart';
import '../../features/monitor/domain/usecases/clear_calls.dart';
import '../../features/monitor/domain/usecases/get_call_by_id.dart';
import '../../features/monitor/domain/usecases/save_call.dart';
import '../../features/monitor/domain/usecases/watch_calls.dart';

/// Composition root: the single instance of every monitor dependency.
/// Shared by the interceptor (writes) and the screens (reads), so it works the
/// same inside any host app without the host setting up providers.
abstract final class Injection {
  static final MonitorRepository repository = MonitorRepositoryImpl(MonitorStore());

  static final WatchCalls watchCalls = WatchCalls(repository);
  static final GetCallById getCallById = GetCallById(repository);
  static final SaveCall saveCall = SaveCall(repository);
  static final ClearCalls clearCalls = ClearCalls(repository);
}
