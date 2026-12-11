import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/entities/captured_call.dart';
import '../../domain/entities/key_value_entry.dart';
import '../../domain/usecases/save_call.dart';

/// Records every request that goes through a Dio instance.
/// Use it through `NetworkMonitor.interceptor`.
class NetworkMonitorInterceptor extends Interceptor {
  NetworkMonitorInterceptor(this._saveCall);

  final SaveCall _saveCall;

  static const _idKey = 'nm_call_id';
  static const _startKey = 'nm_started_at';
  static const _jsonEncoder = JsonEncoder.withIndent('  ');

  int _counter = 0;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final startedAt = DateTime.now();
    final id = '${startedAt.microsecondsSinceEpoch}-${_counter++}';
    options.extra[_idKey] = id;
    options.extra[_startKey] = startedAt;

    _saveCall(_buildCall(options, id: id, startedAt: startedAt, isPending: true));
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _complete(response.requestOptions, response: response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _complete(err.requestOptions, response: err.response, error: err);
    handler.next(err);
  }

  void _complete(RequestOptions options, {Response<dynamic>? response, DioException? error}) {
    final id = options.extra[_idKey] as String?;
    final startedAt = options.extra[_startKey] as DateTime?;
    if (id == null || startedAt == null) return;

    final responseBody = _bodyToString(response?.data);
    _saveCall(_buildCall(
      options,
      id: id,
      startedAt: startedAt,
      isPending: false,
      statusCode: response?.statusCode,
      // Only set when no response arrived (timeout, DNS failure, ...).
      errorType: response == null ? error?.type.name : null,
      durationLabel: _formatDuration(DateTime.now().difference(startedAt)),
      sizeLabel: responseBody == null ? '0 B' : _formatSize(utf8.encode(responseBody).length),
      responseBody: responseBody ?? (response == null ? error?.message : null),
      responseHeaders: [
        if (response != null)
          for (final entry in response.headers.map.entries)
            NmKeyValueEntry(key: entry.key, value: entry.value.join(', ')),
      ],
      responseCookies: _parseSetCookies(response?.headers['set-cookie']),
    ));
  }

  NmCapturedCall _buildCall(
    RequestOptions options, {
    required String id,
    required DateTime startedAt,
    required bool isPending,
    int? statusCode,
    String? errorType,
    String? durationLabel,
    String? sizeLabel,
    String? responseBody,
    List<NmKeyValueEntry> responseHeaders = const [],
    List<NmKeyValueEntry> responseCookies = const [],
  }) {
    final uri = options.uri;
    final cookieHeader = options.headers.entries
        .where((e) => e.key.toLowerCase() == 'cookie')
        .map((e) => '${e.value}')
        .firstOrNull;

    return NmCapturedCall(
      id: id,
      method: options.method.toUpperCase(),
      path: uri.path.isEmpty ? '/' : uri.path,
      query: uri.query.isEmpty ? null : uri.query,
      host: uri.host,
      timestampLabel: _formatTime(startedAt),
      isPending: isPending,
      statusCode: statusCode,
      errorType: errorType,
      durationLabel: durationLabel,
      sizeLabel: sizeLabel,
      requestBody: _bodyToString(options.data),
      responseBody: responseBody,
      requestHeaders: [
        for (final entry in options.headers.entries)
          NmKeyValueEntry(key: entry.key, value: '${entry.value}'),
      ],
      responseHeaders: responseHeaders,
      requestCookies: _parseCookieHeader(cookieHeader),
      responseCookies: responseCookies,
    );
  }

  static String? _bodyToString(Object? data) {
    if (data == null) return null;
    if (data is String) {
      if (data.isEmpty) return null;
      try {
        return _jsonEncoder.convert(jsonDecode(data));
      } on FormatException {
        return data;
      }
    }
    if (data is Map || data is List) {
      try {
        return _jsonEncoder.convert(data);
      } on JsonUnsupportedObjectError {
        return data.toString();
      }
    }
    if (data is FormData) {
      return [
        for (final field in data.fields) '${field.key}: ${field.value}',
        for (final file in data.files) '${file.key}: <file ${file.value.filename ?? ''}>',
      ].join('\n');
    }
    return data.toString();
  }

  static List<NmKeyValueEntry> _parseCookieHeader(String? header) {
    if (header == null || header.isEmpty) return const [];
    return [
      for (final part in header.split(';'))
        if (part.trim().isNotEmpty) _splitPair(part.trim()),
    ];
  }

  static List<NmKeyValueEntry> _parseSetCookies(List<String>? values) {
    if (values == null) return const [];
    return [for (final value in values) _splitPair(value)];
  }

  static NmKeyValueEntry _splitPair(String raw) {
    final i = raw.indexOf('=');
    if (i == -1) return NmKeyValueEntry(key: raw, value: '');
    return NmKeyValueEntry(key: raw.substring(0, i).trim(), value: raw.substring(i + 1).trim());
  }

  static String _formatTime(DateTime t) =>
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatDuration(Duration d) {
    final ms = d.inMilliseconds;
    return ms < 1000 ? '$ms ms' : '${(ms / 1000).toStringAsFixed(2)} s';
  }

  static String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
