// Monitor-specific design tokens that Material's ColorScheme has no slot for:
// status and method colours, JSON syntax colours, code panel surfaces and monospace text roles.

import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/typography.dart';

import 'colors.dart';

/// ThemeExtension holding the monitor's custom tokens. Read with `context.nm`.
@immutable
class NmTokens extends ThemeExtension<NmTokens> {
  const NmTokens({
    required this.surfaceRaised,
    required this.codePanel,
    required this.border,
    required this.borderHover,
    required this.textMuted,
    required this.textFaint,
    required this.status2xx,
    required this.status3xx,
    required this.status4xx,
    required this.status5xx,
    required this.statusError,
    required this.statusPending,
    required this.errorBannerText,
    required this.methodGet,
    required this.methodPost,
    required this.methodPut,
    required this.methodPatch,
    required this.methodDelete,
    required this.methodOther,
    required this.jsonKey,
    required this.jsonString,
    required this.jsonNumber,
    required this.jsonLiteral,
    required this.jsonPunctuation,
    required this.mono,
  });

  /// The only theme the monitor ships.
  static final NmTokens dark = NmTokens(
    surfaceRaised: NmColors.surfaceRaised,
    codePanel: NmColors.codePanel,
    border: NmColors.border,
    borderHover: NmColors.borderHover,
    textMuted: NmColors.textMuted,
    textFaint: NmColors.textFaint,
    status2xx: NmColors.status2xx,
    status3xx: NmColors.status3xx,
    status4xx: NmColors.status4xx,
    status5xx: NmColors.status5xx,
    statusError: NmColors.statusError,
    statusPending: NmColors.statusPending,
    errorBannerText: NmColors.errorBannerText,
    methodGet: NmColors.methodGet,
    methodPost: NmColors.methodPost,
    methodPut: NmColors.methodPut,
    methodPatch: NmColors.methodPatch,
    methodDelete: NmColors.methodDelete,
    methodOther: NmColors.methodOther,
    jsonKey: NmColors.jsonKey,
    jsonString: NmColors.jsonString,
    jsonNumber: NmColors.jsonNumber,
    jsonLiteral: NmColors.jsonLiteral,
    jsonPunctuation: NmColors.jsonPunctuation,
    mono: NmTypography.mono(),
  );

  // Surfaces
  final Color surfaceRaised;
  final Color codePanel;
  final Color border;
  final Color borderHover;
  final Color textMuted;
  final Color textFaint;

  // Status
  final Color status2xx;
  final Color status3xx;
  final Color status4xx;
  final Color status5xx;
  final Color statusError;
  final Color statusPending;
  final Color errorBannerText;

  // Methods
  final Color methodGet;
  final Color methodPost;
  final Color methodPut;
  final Color methodPatch;
  final Color methodDelete;
  final Color methodOther;

  // JSON syntax
  final Color jsonKey;
  final Color jsonString;
  final Color jsonNumber;
  final Color jsonLiteral;
  final Color jsonPunctuation;

  // Monospace text roles
  final NmMonoText mono;

  /// Colour for an HTTP method name; unknown methods fall back to [methodOther].
  Color methodColor(String method) => switch (method.toUpperCase()) {
    'GET' => methodGet,
    'POST' => methodPost,
    'PUT' => methodPut,
    'PATCH' => methodPatch,
    'DELETE' => methodDelete,
    _ => methodOther,
  };

  @override
  NmTokens copyWith({
    Color? surfaceRaised,
    Color? codePanel,
    Color? border,
    Color? borderHover,
    Color? textMuted,
    Color? textFaint,
    Color? status2xx,
    Color? status3xx,
    Color? status4xx,
    Color? status5xx,
    Color? statusError,
    Color? statusPending,
    Color? errorBannerText,
    Color? methodGet,
    Color? methodPost,
    Color? methodPut,
    Color? methodPatch,
    Color? methodDelete,
    Color? methodOther,
    Color? jsonKey,
    Color? jsonString,
    Color? jsonNumber,
    Color? jsonLiteral,
    Color? jsonPunctuation,
    NmMonoText? mono,
  }) =>
      NmTokens(
        surfaceRaised: surfaceRaised ?? this.surfaceRaised,
        codePanel: codePanel ?? this.codePanel,
        border: border ?? this.border,
        borderHover: borderHover ?? this.borderHover,
        textMuted: textMuted ?? this.textMuted,
        textFaint: textFaint ?? this.textFaint,
        status2xx: status2xx ?? this.status2xx,
        status3xx: status3xx ?? this.status3xx,
        status4xx: status4xx ?? this.status4xx,
        status5xx: status5xx ?? this.status5xx,
        statusError: statusError ?? this.statusError,
        statusPending: statusPending ?? this.statusPending,
        errorBannerText: errorBannerText ?? this.errorBannerText,
        methodGet: methodGet ?? this.methodGet,
        methodPost: methodPost ?? this.methodPost,
        methodPut: methodPut ?? this.methodPut,
        methodPatch: methodPatch ?? this.methodPatch,
        methodDelete: methodDelete ?? this.methodDelete,
        methodOther: methodOther ?? this.methodOther,
        jsonKey: jsonKey ?? this.jsonKey,
        jsonString: jsonString ?? this.jsonString,
        jsonNumber: jsonNumber ?? this.jsonNumber,
        jsonLiteral: jsonLiteral ?? this.jsonLiteral,
        jsonPunctuation: jsonPunctuation ?? this.jsonPunctuation,
        mono: mono ?? this.mono,
      );

  @override
  NmTokens lerp(covariant NmTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return NmTokens(
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      codePanel: c(codePanel, other.codePanel),
      border: c(border, other.border),
      borderHover: c(borderHover, other.borderHover),
      textMuted: c(textMuted, other.textMuted),
      textFaint: c(textFaint, other.textFaint),
      status2xx: c(status2xx, other.status2xx),
      status3xx: c(status3xx, other.status3xx),
      status4xx: c(status4xx, other.status4xx),
      status5xx: c(status5xx, other.status5xx),
      statusError: c(statusError, other.statusError),
      statusPending: c(statusPending, other.statusPending),
      errorBannerText: c(errorBannerText, other.errorBannerText),
      methodGet: c(methodGet, other.methodGet),
      methodPost: c(methodPost, other.methodPost),
      methodPut: c(methodPut, other.methodPut),
      methodPatch: c(methodPatch, other.methodPatch),
      methodDelete: c(methodDelete, other.methodDelete),
      methodOther: c(methodOther, other.methodOther),
      jsonKey: c(jsonKey, other.jsonKey),
      jsonString: c(jsonString, other.jsonString),
      jsonNumber: c(jsonNumber, other.jsonNumber),
      jsonLiteral: c(jsonLiteral, other.jsonLiteral),
      jsonPunctuation: c(jsonPunctuation, other.jsonPunctuation),
      mono: NmMonoText.lerp(mono, other.mono, t),
    );
  }
}

/// Short access to the tokens: `context.nm.status2xx`, `context.nm.mono.path`.
extension NmTokensContext on BuildContext {
  NmTokens get nm => Theme.of(this).extension<NmTokens>() ?? NmTokens.dark;
}