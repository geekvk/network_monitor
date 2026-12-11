import '../entities/captured_call.dart';
import '../repositories/monitor_repository.dart';

class GetCallById {
  const GetCallById(this._repository);

  final MonitorRepository _repository;

  NmCapturedCall? call(String id) => _repository.findById(id);
}
