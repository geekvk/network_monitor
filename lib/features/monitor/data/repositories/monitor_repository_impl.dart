import 'dart:async';

import '../../domain/entities/captured_call.dart';
import '../../domain/repositories/monitor_repository.dart';
import '../datasources/monitor_store.dart';

class MonitorRepositoryImpl implements MonitorRepository {
  MonitorRepositoryImpl(this._store);

  final MonitorStore _store;

  @override
  List<NmCapturedCall> get calls => _store.calls;

  @override
  Stream<List<NmCapturedCall>> watchCalls() {
    late final StreamController<List<NmCapturedCall>> controller;
    void emit() => controller.add(_store.calls);
    controller = StreamController<List<NmCapturedCall>>(
      onListen: () => _store.addListener(emit),
      onCancel: () => _store.removeListener(emit),
    );
    return controller.stream;
  }

  @override
  NmCapturedCall? findById(String id) => _store.findById(id);

  @override
  void save(NmCapturedCall call) => _store.upsert(call);

  @override
  void clear() => _store.clear();
}
