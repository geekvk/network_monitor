import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/captured_call.dart';
import '../../domain/usecases/get_call_by_id.dart';
import '../../domain/usecases/watch_calls.dart';
import '../widgets/nm_call_detail.dart';

/// State for one call's detail screen. Follows the call live, so a pending
/// request updates when its response arrives.
class CallDetailViewModel extends ChangeNotifier {
  CallDetailViewModel({
    required this.callId,
    required this._getCallById,
    required WatchCalls watchCalls,
  }) {
    _call = _getCallById(callId);
    _subscription = watchCalls().listen((_) {
      final next = _getCallById(callId);
      if (identical(next, _call)) return;
      _call = next;
      notifyListeners();
    });
  }

  final String callId;
  final GetCallById _getCallById;
  late final StreamSubscription<List<NmCapturedCall>> _subscription;

  NmCapturedCall? _call;

  /// Null when the call doesn't exist (cleared, or an unknown id in a link).
  NmCallDetailData? get detail {
    final call = _call;
    return call == null ? null : NmCallDetailData.fromCapturedCall(call);
  }

  bool get isNotFound => _call == null;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
