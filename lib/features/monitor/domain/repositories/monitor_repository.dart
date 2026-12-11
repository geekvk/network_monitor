import '../entities/captured_call.dart';

/// Contract for captured network calls. The data layer implements it;
/// view models only ever see this.
abstract interface class MonitorRepository {
  /// Current calls, newest first.
  List<NmCapturedCall> get calls;

  /// Emits the full list whenever a call is added, updated or cleared.
  Stream<List<NmCapturedCall>> watchCalls();

  NmCapturedCall? findById(String id);

  /// Adds a new call or replaces the one with the same id (pending → finished).
  void save(NmCapturedCall call);

  void clear();
}
