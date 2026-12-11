// Maps a call's HTTP status (or Dio error / pending state) to its colour, code text and labels.
// Colour is always paired with a code or label so meaning never depends on colour alone.

import 'package:flutter/cupertino.dart';
import 'package:flutter/painting.dart';
import 'package:network_monitor/core/theme/token.dart';

import 'colors.dart';

/// Visual category of a captured call.
enum NmStatusKind { success, redirect, clientError, serverError, error, pending }

/// Fill and border derived from one colour: 12% fill and 35% border, as used by pills, status blocks and banners.
@immutable
class NmTint {
  const NmTint(this.color);

  final Color color;

  Color get fill => color.withValues(alpha: NmColors.tintFillAlpha);
  Color get border => color.withValues(alpha: NmColors.tintBorderAlpha);
}

/// Resolved presentation for one call's status: pill text, summary title and subtitle, and colour.
@immutable
class NmStatusStyle {
  const NmStatusStyle({
    required this.kind,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final NmStatusKind kind;

  /// Text in the pill and status block: "200", "ERR", or empty for pending (shown as a spinner).
  final String code;

  /// Summary title, e.g. "OK", "Unprocessable Entity", "No response", "Pending".
  final String title;

  /// Summary subtitle, e.g. "Success", "Client error", the Dio error type, "Waiting for response".
  final String subtitle;

  final Color color;

  NmTint get tint => NmTint(color);

  /// Builds the style. [errorType] is the DioExceptionType name (e.g. "connectionTimeout") when no response arrived.
  factory NmStatusStyle.resolve(
      NmTokens tokens, {
        int? statusCode,
        bool isPending = false,
        String? errorType,
      }) {
    if (isPending) {
      return NmStatusStyle(
        kind: NmStatusKind.pending,
        code: '',
        title: 'Pending',
        subtitle: 'Waiting for response',
        color: tokens.statusPending,
      );
    }
    if (statusCode == null) {
      return NmStatusStyle(
        kind: NmStatusKind.error,
        code: 'ERR',
        title: 'No response',
        subtitle: errorType ?? 'unknown',
        color: tokens.statusError,
      );
    }

    final (kind, subtitle, color) = switch (statusCode) {
      >= 500 => (NmStatusKind.serverError, 'Server error', tokens.status5xx),
      >= 400 => (NmStatusKind.clientError, 'Client error', tokens.status4xx),
      >= 300 => (NmStatusKind.redirect, 'Redirect', tokens.status3xx),
      _ => (NmStatusKind.success, 'Success', tokens.status2xx),
    };

    return NmStatusStyle(
      kind: kind,
      code: '$statusCode',
      title: reasonPhrase(statusCode),
      subtitle: subtitle,
      color: color,
    );
  }

  /// Standard reason phrase for common codes; falls back to "HTTP <code>".
  static String reasonPhrase(int code) => switch (code) {
    200 => 'OK',
    201 => 'Created',
    202 => 'Accepted',
    204 => 'No Content',
    301 => 'Moved Permanently',
    302 => 'Found',
    304 => 'Not Modified',
    307 => 'Temporary Redirect',
    308 => 'Permanent Redirect',
    400 => 'Bad Request',
    401 => 'Unauthorized',
    403 => 'Forbidden',
    404 => 'Not Found',
    405 => 'Method Not Allowed',
    408 => 'Request Timeout',
    409 => 'Conflict',
    413 => 'Payload Too Large',
    415 => 'Unsupported Media Type',
    422 => 'Unprocessable Entity',
    429 => 'Too Many Requests',
    500 => 'Internal Server Error',
    501 => 'Not Implemented',
    502 => 'Bad Gateway',
    503 => 'Service Unavailable',
    504 => 'Gateway Timeout',
    _ => 'HTTP $code',
  };
}