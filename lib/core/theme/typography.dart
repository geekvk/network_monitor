// Type scale: Inter for UI text, JetBrains Mono for URLs, paths, codes, headers and JSON.
// Both fonts are bundled with the package (see pubspec), so nothing is loaded over the network.

import 'package:flutter/material.dart';

import 'colors.dart';


/// Font family names as declared in the package's pubspec.
abstract final class NmFonts {
  static const String package = 'network_monitor';
  static const String sans = 'Inter';
  static const String mono = 'JetBrainsMono';

  /// Full asset family name, for APIs with no `package` argument (e.g. ThemeData.fontFamily).
  static const String sansQualified = 'packages/$package/$sans';
}

/// Builds the Material [TextTheme] and the monospace roles.
abstract final class NmTypography {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle _sans(double size, FontWeight weight, {double? height, Color color = NmColors.text}) =>
      TextStyle(
        fontFamily: NmFonts.sans,
        package: NmFonts.package,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        fontFeatures: _tabular,
      );

  static TextStyle _mono(double size, FontWeight weight, {double? height, Color color = NmColors.text, double? spacing}) =>
      TextStyle(
        fontFamily: NmFonts.mono,
        package: NmFonts.package,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color,
        letterSpacing: spacing,
      );

  /// Material roles used by stock widgets (app bar, tabs, buttons, inputs, snackbars).
  static TextTheme textTheme() => TextTheme(
    titleLarge: _sans(18, FontWeight.w600, height: 22 / 18), // app bar title
    titleMedium: _sans(16, FontWeight.w600, height: 20 / 16), // summary title ("OK")
    titleSmall: _sans(14, FontWeight.w600),
    bodyLarge: _sans(16, FontWeight.w400, height: 1.5),
    bodyMedium: _sans(14, FontWeight.w400, height: 1.5), // empty-state body, input text
    bodySmall: _sans(12.5, FontWeight.w400, height: 1.45, color: NmColors.textMuted), // host, subtitles
    labelLarge: _sans(14, FontWeight.w500), // tabs, segmented toggle
    labelMedium: _sans(13, FontWeight.w500), // chips, outlined buttons
    labelSmall: _sans(12, FontWeight.w500, color: NmColors.textMuted), // stat labels
  );

  /// Monospace roles, exposed through NmTokens.mono.
  static NmMonoText mono() => NmMonoText(
    title: _mono(16, FontWeight.w600), // detail app bar path
    path: _mono(14, FontWeight.w600), // call card path
    query: _mono(14, FontWeight.w400, color: NmColors.textMuted), // query string after path
    url: _mono(12, FontWeight.w400, height: 1.5), // full URL in summary
    code: _mono(12.5, FontWeight.w400, height: 21 / 12.5, color: NmColors.jsonPunctuation), // JSON panel
    lineNumber: _mono(12.5, FontWeight.w400, height: 21 / 12.5, color: NmColors.textFaint),
    rowKey: _mono(11.5, FontWeight.w400, color: NmColors.accent), // header / param / cookie key
    rowValue: _mono(13, FontWeight.w400, height: 19 / 13), // header / param / cookie value
    badge: _mono(11, FontWeight.w600, height: 1, spacing: 0.2), // method and status pills
    meta: _mono(11.5, FontWeight.w400, color: NmColors.textMuted), // time · duration · size
    stat: _mono(20, FontWeight.w600, height: 24 / 20), // stats card numbers
    statusBlock: _mono(20, FontWeight.w700), // "200" in the summary block
  );
}

/// Monospace text styles. Immutable and lerp-able so it can live in a ThemeExtension.
@immutable
class NmMonoText {
  const NmMonoText({
    required this.title,
    required this.path,
    required this.query,
    required this.url,
    required this.code,
    required this.lineNumber,
    required this.rowKey,
    required this.rowValue,
    required this.badge,
    required this.meta,
    required this.stat,
    required this.statusBlock,
  });

  final TextStyle title;
  final TextStyle path;
  final TextStyle query;
  final TextStyle url;
  final TextStyle code;
  final TextStyle lineNumber;
  final TextStyle rowKey;
  final TextStyle rowValue;
  final TextStyle badge;
  final TextStyle meta;
  final TextStyle stat;
  final TextStyle statusBlock;

  static NmMonoText lerp(NmMonoText a, NmMonoText b, double t) => NmMonoText(
    title: TextStyle.lerp(a.title, b.title, t)!,
    path: TextStyle.lerp(a.path, b.path, t)!,
    query: TextStyle.lerp(a.query, b.query, t)!,
    url: TextStyle.lerp(a.url, b.url, t)!,
    code: TextStyle.lerp(a.code, b.code, t)!,
    lineNumber: TextStyle.lerp(a.lineNumber, b.lineNumber, t)!,
    rowKey: TextStyle.lerp(a.rowKey, b.rowKey, t)!,
    rowValue: TextStyle.lerp(a.rowValue, b.rowValue, t)!,
    badge: TextStyle.lerp(a.badge, b.badge, t)!,
    meta: TextStyle.lerp(a.meta, b.meta, t)!,
    stat: TextStyle.lerp(a.stat, b.stat, t)!,
    statusBlock: TextStyle.lerp(a.statusBlock, b.statusBlock, t)!,
  );
}