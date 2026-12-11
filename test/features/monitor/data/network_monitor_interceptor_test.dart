import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio_traffic/features/monitor/data/datasources/monitor_store.dart';
import 'package:dio_traffic/features/monitor/data/datasources/network_monitor_interceptor.dart';
import 'package:dio_traffic/features/monitor/data/repositories/monitor_repository_impl.dart';
import 'package:dio_traffic/features/monitor/domain/entities/captured_call.dart';
import 'package:dio_traffic/features/monitor/domain/repositories/monitor_repository.dart';
import 'package:dio_traffic/features/monitor/domain/usecases/save_call.dart';

import '../../../helpers.dart';

void main() {
  late MonitorRepository repository;
  late Dio dio;

  setUp(() {
    repository = MonitorRepositoryImpl(MonitorStore());
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..interceptors.add(NetworkMonitorInterceptor(SaveCall(repository)));
  });

  NmCapturedCall only() => repository.calls.single;

  test('records a successful call with bodies, headers and cookies', () async {
    dio.httpClientAdapter = FakeAdapter.json(
      {'id': 101, 'title': 'hello'},
      status: 201,
      headers: {
        'set-cookie': ['session=abc; Path=/; HttpOnly'],
      },
    );

    await dio.post(
      '/posts',
      queryParameters: {'draft': 'true'},
      data: {'title': 'hello'},
      options: Options(headers: {'cookie': 'theme=dark; locale=en'}),
    );

    final call = only();
    expect(call.method, 'POST');
    expect(call.host, 'api.test');
    expect(call.path, '/posts');
    expect(call.query, 'draft=true');
    expect(call.statusCode, 201);
    expect(call.isPending, isFalse);
    expect(call.errorType, isNull);
    expect(call.requestBody, contains('"title": "hello"')); // pretty-printed
    expect(call.responseBody, contains('"id": 101'));
    expect(call.durationLabel, isNotNull);
    expect(call.sizeLabel, endsWith('B'));
    expect(call.requestCookies.map((e) => e.key), ['theme', 'locale']);
    expect(call.responseCookies.single.key, 'session');
    expect(call.responseHeaders.map((e) => e.key), contains('content-type'));
  });

  test('saves the call as pending first, then completes it under the same id', () async {
    final states = <NmCapturedCall>[];
    final saveCall = SaveCall(repository);
    dio.interceptors
      ..clear()
      ..add(NetworkMonitorInterceptor(_Spy(saveCall, states.add)));
    dio.httpClientAdapter = FakeAdapter.json({'ok': true});

    await dio.get('/ping');

    expect(states, hasLength(2));
    expect(states.first.isPending, isTrue);
    expect(states.last.isPending, isFalse);
    expect(states.first.id, states.last.id);
    expect(repository.calls, hasLength(1));
  });

  test('records a 404 with its status and body', () async {
    dio.httpClientAdapter = FakeAdapter.json({'error': 'not found'}, status: 404);

    await expectLater(dio.get('/posts/0'), throwsA(isA<DioException>()));

    final call = only();
    expect(call.statusCode, 404);
    expect(call.errorType, isNull);
    expect(call.responseBody, contains('not found'));
    expect(call.isFailed, isTrue);
  });

  test('records a call with no response as an error type', () async {
    dio.httpClientAdapter = FakeAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'host unreachable',
      ),
    );

    await expectLater(dio.get('/offline'), throwsA(isA<DioException>()));

    final call = only();
    expect(call.statusCode, isNull);
    expect(call.isPending, isFalse);
    expect(call.errorType, 'connectionError');
  });
}

/// Wraps SaveCall to record every state the interceptor saves.
class _Spy implements SaveCall {
  _Spy(this._inner, this._onSave);

  final SaveCall _inner;
  final void Function(NmCapturedCall) _onSave;

  @override
  void call(NmCapturedCall capturedCall) {
    _onSave(capturedCall);
    _inner(capturedCall);
  }
}
