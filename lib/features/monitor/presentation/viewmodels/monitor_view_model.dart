import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/captured_call.dart';
import '../../domain/usecases/clear_calls.dart';
import '../../domain/usecases/watch_calls.dart';
import '../widgets/nm_captured_call.dart' show NmFilterCategory;

/// State and actions for the monitor list screen.
class MonitorViewModel extends ChangeNotifier {
  MonitorViewModel({
    required WatchCalls watchCalls,
    required this._clearCalls,
  }) : _calls = watchCalls.current() {
    _subscription = watchCalls().listen((calls) {
      _calls = calls;
      notifyListeners();
    });
  }

  final ClearCalls _clearCalls;
  late final StreamSubscription<List<NmCapturedCall>> _subscription;

  List<NmCapturedCall> _calls;
  NmFilterCategory _selectedFilter = NmFilterCategory.all;
  String _query = '';

  // ---- State

  List<NmCapturedCall> get calls => _calls;
  NmFilterCategory get selectedFilter => _selectedFilter;
  String get query => _query;
  bool get isEmpty => _calls.isEmpty;

  int get totalCount => _calls.length;
  int get successCount => _calls.where((c) => c.isSuccess).length;
  int get failedCount => _calls.where((c) => c.isFailed).length;
  int get pendingCount => _calls.where((c) => c.isPending).length;

  String get subtitle => switch (totalCount) {
        0 => 'No requests captured',
        1 => '1 request captured',
        final n => '$n requests captured',
      };

  /// Calls matching the selected chip and the search text.
  List<NmCapturedCall> get filteredCalls => _calls
      .where((c) => _matchesCategory(c, _selectedFilter) && _matchesQuery(c, _query))
      .toList(growable: false);

  Map<NmFilterCategory, int> get chipCounts => {
        for (final category in NmFilterCategory.values)
          category: _calls.where((c) => _matchesCategory(c, category)).length,
      };

  // ---- Actions

  void selectFilter(NmFilterCategory category) {
    if (category == _selectedFilter) return;
    _selectedFilter = category;
    notifyListeners();
  }

  void search(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  /// Clears every call and resets the filter and search.
  void clearAll() {
    _selectedFilter = NmFilterCategory.all;
    _query = '';
    _clearCalls();
    notifyListeners();
  }

  // ---- Matching

  static bool _matchesCategory(NmCapturedCall call, NmFilterCategory category) {
    if (category == NmFilterCategory.all) return true;
    if (category == NmFilterCategory.errors) {
      return !call.isPending && call.statusCode == null;
    }
    final code = call.statusCode;
    if (call.isPending || code == null) return false;
    return switch (category) {
      NmFilterCategory.c2xx => code >= 200 && code < 300,
      NmFilterCategory.c3xx => code >= 300 && code < 400,
      NmFilterCategory.c4xx => code >= 400 && code < 500,
      NmFilterCategory.c5xx => code >= 500 && code < 600,
      NmFilterCategory.all || NmFilterCategory.errors => true,
    };
  }

  static bool _matchesQuery(NmCapturedCall call, String q) {
    final trimmed = q.trim().toLowerCase();
    if (trimmed.isEmpty) return true;
    return call.path.toLowerCase().contains(trimmed) ||
        (call.query?.toLowerCase().contains(trimmed) ?? false) ||
        call.host.toLowerCase().contains(trimmed) ||
        call.method.toLowerCase().contains(trimmed) ||
        (call.statusCode?.toString().contains(trimmed) ?? false) ||
        (call.isPending && 'pending'.contains(trimmed)) ||
        (call.statusCode == null && !call.isPending && 'err'.contains(trimmed));
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
