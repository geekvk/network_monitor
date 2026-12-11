import '../entities/captured_call.dart';
import '../repositories/monitor_repository.dart';

/// Records a call. Whatever captures traffic from your real API calls this:
/// once when the request starts (isPending: true) and again with the same id
/// when the response or error arrives.
class SaveCall {
  const SaveCall(this._repository);

  final MonitorRepository _repository;

  void call(NmCapturedCall capturedCall) => _repository.save(capturedCall);
}
