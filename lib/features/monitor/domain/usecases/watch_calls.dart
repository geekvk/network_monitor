import '../entities/captured_call.dart';
import '../repositories/monitor_repository.dart';

class WatchCalls {
  const WatchCalls(this._repository);

  final MonitorRepository _repository;

  /// Current list now, then every change.
  List<NmCapturedCall> current() => _repository.calls;

  Stream<List<NmCapturedCall>> call() => _repository.watchCalls();
}
