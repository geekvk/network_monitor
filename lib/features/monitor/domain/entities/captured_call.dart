import 'package:flutter/foundation.dart';

import 'key_value_entry.dart';

/// One HTTP call seen by the monitor.
@immutable
class NmCapturedCall {
  const NmCapturedCall({
    required this.id,
    required this.method,
    required this.path,
    required this.host,
    required this.timestampLabel,
    this.query,
    this.durationLabel,
    this.sizeLabel,
    this.statusCode,
    this.isPending = false,
    this.errorType,
    this.requestBody,
    this.responseBody,
    this.requestHeaders = const [],
    this.responseHeaders = const [],
    this.requestCookies = const [],
    this.responseCookies = const [],
  });

  final String id;
  final String method;
  final String path;
  final String? query;
  final String host;
  final String timestampLabel;
  final String? durationLabel;
  final String? sizeLabel;
  final int? statusCode;
  final bool isPending;
  final String? errorType;

  /// Raw request / response bodies (usually JSON). Null when there was none.
  final String? requestBody;
  final String? responseBody;

  final List<NmKeyValueEntry> requestHeaders;
  final List<NmKeyValueEntry> responseHeaders;
  final List<NmKeyValueEntry> requestCookies;
  final List<NmKeyValueEntry> responseCookies;

  bool get isSuccess => !isPending && statusCode != null && statusCode! >= 200 && statusCode! < 300;
  bool get isFailed => !isPending && (statusCode == null || statusCode! >= 400);
}
