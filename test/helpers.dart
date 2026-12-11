import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio_traffic/features/monitor/domain/entities/captured_call.dart';

/// Builds a captured call with sensible defaults.
NmCapturedCall testCall(
  String id, {
  String method = 'GET',
  String path = '/posts',
  String host = 'api.test',
  int? statusCode,
  bool isPending = false,
  String? errorType,
}) =>
    NmCapturedCall(
      id: id,
      method: method,
      path: path,
      host: host,
      timestampLabel: '10:00:00',
      statusCode: statusCode,
      isPending: isPending,
      errorType: errorType,
    );

/// Fake network for Dio: answers from [handler] instead of the internet.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? _, Future<void>? _) =>
      handler(options);

  @override
  void close({bool force = false}) {}

  /// Always answers [status] with [body] encoded as JSON.
  static FakeAdapter json(Object? body, {int status = 200, Map<String, List<String>> headers = const {}}) =>
      FakeAdapter((_) async => ResponseBody.fromString(
            jsonEncode(body),
            status,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
              ...headers,
            },
          ));
}
