import 'package:flutter/foundation.dart';

import 'nm_captured_call.dart';

enum NmDetailDirection { request, response }

/// Tabs on the detail screen, in display order (index matches the TabBar).
enum NmDetailTab { body, headers, cookies, info }

enum NmBodyFormat { pretty, raw }

@immutable
class NmKeyValueEntry {
  const NmKeyValueEntry({
    required this.key,
    required this.value,
  });

  final String key;
  final String value;
}

@immutable
class NmCallDetailData {
  const NmCallDetailData({
    required this.method,
    required this.path,
    required this.fullUrl,
    this.statusCode,
    this.isPending = false,
    this.errorType,
    this.durationLabel,
    this.sizeLabel,
    this.requestBody,
    this.requestHeaders = const [],
    this.requestCookies = const [],
    this.requestInfo = const [],
    this.responseBody,
    this.responseHeaders = const [],
    this.responseCookies = const [],
    this.responseInfo = const [],
  });

  /// Builds a detail view from a list entry. Bodies, headers and cookies are empty
  /// until the captured call model carries them.
  factory NmCallDetailData.fromCapturedCall(NmCapturedCall call) {
    final query = call.query;
    final fullUrl = 'https://${call.host}${call.path}'
        '${query == null || query.isEmpty ? '' : (query.startsWith('?') ? query : '?$query')}';
    return NmCallDetailData(
      method: call.method,
      path: call.path,
      fullUrl: fullUrl,
      statusCode: call.statusCode,
      isPending: call.isPending,
      errorType: call.errorType,
      durationLabel: call.durationLabel,
      sizeLabel: call.sizeLabel,
      requestBody: call.requestBody,
      responseBody: call.responseBody,
      requestInfo: [
        NmKeyValueEntry(key: 'method', value: call.method),
        NmKeyValueEntry(key: 'url', value: fullUrl),
        NmKeyValueEntry(key: 'time', value: call.timestampLabel),
      ],
    );
  }

  final String method;
  final String path;
  final String fullUrl;
  final int? statusCode;
  final bool isPending;
  final String? errorType;
  final String? durationLabel;
  final String? sizeLabel;

  final String? requestBody;
  final List<NmKeyValueEntry> requestHeaders;
  final List<NmKeyValueEntry> requestCookies;
  final List<NmKeyValueEntry> requestInfo;

  final String? responseBody;
  final List<NmKeyValueEntry> responseHeaders;
  final List<NmKeyValueEntry> responseCookies;
  final List<NmKeyValueEntry> responseInfo;
}