import 'package:flutter/foundation.dart';

import '../../domain/entities/captured_call.dart';

/// In-memory list of captured calls, newest first. Screens listen to it;
/// whatever captures network traffic writes to it.
class MonitorStore extends ChangeNotifier {
  MonitorStore({this.maxCalls = 500});

  /// Oldest calls are dropped beyond this many.
  final int maxCalls;

  final List<NmCapturedCall> _calls = [];

  List<NmCapturedCall> get calls => List.unmodifiable(_calls);

  NmCapturedCall? findById(String id) {
    for (final call in _calls) {
      if (call.id == id) return call;
    }
    return null;
  }

  /// Adds a new call, or replaces the one with the same id (pending → finished).
  void upsert(NmCapturedCall call) {
    final index = _calls.indexWhere((c) => c.id == call.id);
    if (index == -1) {
      _calls.insert(0, call);
      if (_calls.length > maxCalls) _calls.removeLast();
    } else {
      _calls[index] = call;
    }
    notifyListeners();
  }

  void clear() {
    if (_calls.isEmpty) return;
    _calls.clear();
    notifyListeners();
  }
}
