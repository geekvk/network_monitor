import 'package:flutter_test/flutter_test.dart';
import 'package:dio_traffic/features/monitor/data/datasources/monitor_store.dart';
import 'package:dio_traffic/features/monitor/data/repositories/monitor_repository_impl.dart';
import 'package:dio_traffic/features/monitor/domain/repositories/monitor_repository.dart';
import 'package:dio_traffic/features/monitor/domain/usecases/clear_calls.dart';
import 'package:dio_traffic/features/monitor/domain/usecases/watch_calls.dart';
import 'package:dio_traffic/features/monitor/presentation/viewmodels/monitor_view_model.dart';
import 'package:dio_traffic/features/monitor/presentation/widgets/nm_captured_call.dart';

import '../../../helpers.dart';

void main() {
  late MonitorRepository repository;
  late MonitorViewModel vm;

  setUp(() {
    repository = MonitorRepositoryImpl(MonitorStore());
    vm = MonitorViewModel(
      watchCalls: WatchCalls(repository),
      clearCalls: ClearCalls(repository),
    );
  });

  tearDown(() => vm.dispose());

  /// Saves calls and lets the repository stream deliver them.
  Future<void> save(List<NmCapturedCall> calls) async {
    for (final c in calls) {
      repository.save(c);
    }
    await Future<void>.delayed(Duration.zero);
  }

  final sample = [
    testCall('1', path: '/users', statusCode: 200),
    testCall('2', path: '/redirect', statusCode: 301),
    testCall('3', path: '/missing', statusCode: 404),
    testCall('4', path: '/broken', statusCode: 500),
    testCall('5', path: '/offline', errorType: 'connectionError'),
    testCall('6', method: 'POST', path: '/orders', isPending: true),
  ];

  test('starts empty', () {
    expect(vm.isEmpty, isTrue);
    expect(vm.subtitle, 'No requests captured');
  });

  test('updates when calls are saved, newest first', () async {
    await save(sample);
    expect(vm.totalCount, 6);
    expect(vm.calls.first.id, '6');
  });

  test('stats count success, failed and pending', () async {
    await save(sample);
    expect(vm.successCount, 1);
    expect(vm.failedCount, 3); // 404, 500, connection error
    expect(vm.pendingCount, 1);
  });

  test('subtitle uses singular for one call', () async {
    await save([sample.first]);
    expect(vm.subtitle, '1 request captured');
    await save([sample[1]]);
    expect(vm.subtitle, '2 requests captured');
  });

  test('chip counts per category', () async {
    await save(sample);
    expect(vm.chipCounts, {
      NmFilterCategory.all: 6,
      NmFilterCategory.c2xx: 1,
      NmFilterCategory.c3xx: 1,
      NmFilterCategory.c4xx: 1,
      NmFilterCategory.c5xx: 1,
      NmFilterCategory.errors: 1,
    });
  });

  test('filter chip narrows the list', () async {
    await save(sample);
    vm.selectFilter(NmFilterCategory.c4xx);
    expect(vm.filteredCalls.map((c) => c.path), ['/missing']);
    vm.selectFilter(NmFilterCategory.errors);
    expect(vm.filteredCalls.map((c) => c.path), ['/offline']);
  });

  test('search matches path, method, status and "pending"', () async {
    await save(sample);
    vm.search('miss');
    expect(vm.filteredCalls.map((c) => c.path), ['/missing']);
    vm.search('post');
    expect(vm.filteredCalls.map((c) => c.path), ['/orders']);
    vm.search('500');
    expect(vm.filteredCalls.map((c) => c.path), ['/broken']);
    vm.search('pending');
    expect(vm.filteredCalls.map((c) => c.path), ['/orders']);
  });

  test('filter and search combine', () async {
    await save(sample);
    vm.selectFilter(NmFilterCategory.c2xx);
    vm.search('miss');
    expect(vm.filteredCalls, isEmpty);
  });

  test('clearAll empties calls and resets filter and search', () async {
    await save(sample);
    vm.selectFilter(NmFilterCategory.c5xx);
    vm.search('x');
    vm.clearAll();
    await Future<void>.delayed(Duration.zero);
    expect(vm.isEmpty, isTrue);
    expect(vm.selectedFilter, NmFilterCategory.all);
    expect(vm.query, '');
  });

  test('a pending call is replaced when it completes', () async {
    await save([testCall('9', isPending: true)]);
    await save([testCall('9', statusCode: 201)]);
    expect(vm.totalCount, 1);
    expect(vm.calls.single.statusCode, 201);
    expect(vm.pendingCount, 0);
  });
}
