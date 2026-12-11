// Raw colour palette for the network monitor: the single source of every hex value in the design.
// Widgets should not read this directly; they use the ColorScheme or NmTokens (context.nm).

import 'dart:ui' show Color;

/// Fixed dark palette. The monitor ships one theme so it looks identical in any host app.
abstract final class NmColors {
  // Surfaces
  static const Color background = Color(0xFF0B1020);
  static const Color surface = Color(0xFF141A2E);
  static const Color surfaceRaised = Color(0xFF1C2339);
  static const Color codePanel = Color(0xFF070A14);
  static const Color border = Color(0xFF262E47);
  static const Color borderHover = Color(0xFF3A4466);

  // Text
  static const Color text = Color(0xFFE6E9F2);
  static const Color textMuted = Color(0xFF8A93A8);

  /// About 3.3:1 on [background]. Use only for decoration (line numbers, dividers), never for text people must read.
  static const Color textFaint = Color(0xFF5C6580);

  // Accent (lavender)
  static const Color accent = Color(0xFFC7B9FF);
  static const Color onAccent = Color(0xFF1A1440);
  static const Color accentContainer = Color(0xFF2A2848);

  // HTTP status
  static const Color status2xx = Color(0xFF4ADE80);
  static const Color status3xx = Color(0xFF60A5FA);
  static const Color status4xx = Color(0xFFFBBF24);
  static const Color status5xx = Color(0xFFF87171);
  static const Color statusError = Color(0xFFF87171);
  static const Color statusPending = Color(0xFF8A93A8);
  static const Color onStatusError = Color(0xFF2A0A0A);
  static const Color errorBannerText = Color(0xFFFECACA);

  // HTTP methods
  static const Color methodGet = Color(0xFF4ADE80);
  static const Color methodPost = Color(0xFF60A5FA);
  static const Color methodPut = Color(0xFFFBBF24);
  static const Color methodPatch = Color(0xFFC084FC);
  static const Color methodDelete = Color(0xFFF87171);
  static const Color methodOther = Color(0xFF8A93A8);

  // JSON syntax highlighting
  static const Color jsonKey = Color(0xFFC7B9FF);
  static const Color jsonString = Color(0xFF86EFAC);
  static const Color jsonNumber = Color(0xFFFCD34D);
  static const Color jsonLiteral = Color(0xFF7DD3FC); // true / false / null
  static const Color jsonPunctuation = Color(0xFF9AA3B8);

  // Tint strengths for pills, status blocks and selected chips
  static const double tintFillAlpha = 0.12;
  static const double tintBorderAlpha = 0.35;
  static const double chipSelectedAlpha = 0.14;
}