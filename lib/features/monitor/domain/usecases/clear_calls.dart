import '../repositories/monitor_repository.dart';

class ClearCalls {
  const ClearCalls(this._repository);

  final MonitorRepository _repository;

  void call() => _repository.clear();
}
