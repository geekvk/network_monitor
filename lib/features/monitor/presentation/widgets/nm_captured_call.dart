import 'package:flutter/foundation.dart';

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

  bool get isSuccess => !isPending && statusCode != null && statusCode! >= 200 && statusCode! < 300;
  bool get isFailed => !isPending && (statusCode == null || statusCode! >= 400);
}

enum NmFilterCategory { all, c2xx, c3xx, c4xx, c5xx, errors }

extension NmFilterCategoryLabel on NmFilterCategory {
  String get label => switch (this) {
    NmFilterCategory.all => 'All',
    NmFilterCategory.c2xx => '2xx',
    NmFilterCategory.c3xx => '3xx',
    NmFilterCategory.c4xx => '4xx',
    NmFilterCategory.c5xx => '5xx',
    NmFilterCategory.errors => 'Errors',
  };
}