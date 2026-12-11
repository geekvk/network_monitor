// Builds the monitor's Material 3 ThemeData: ColorScheme, text theme and every component theme
// the screens use (app bar, cards, search field, filter chips, segmented toggle, tabs, buttons, snackbar).
// Requires Flutter 3.29+ (CardThemeData, TabBarThemeData, Color.withValues).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio_traffic/core/theme/token.dart';
import 'package:dio_traffic/core/theme/typography.dart';

import 'colors.dart';
import 'dimension.dart';

/// Entry point for the monitor theme. The host app's theme is never used.
abstract final class NmTheme {
  /// Cached instance; ThemeData is immutable, so one is shared by every monitor route.
  static final ThemeData dark = _build();

  static Color _a(Color c, double alpha) => c.withValues(alpha: alpha);

  static ThemeData _build() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: NmColors.accent,
      onPrimary: NmColors.onAccent,
      primaryContainer: NmColors.accentContainer,
      onPrimaryContainer: NmColors.accent,
      secondary: NmColors.accent,
      onSecondary: NmColors.onAccent,
      tertiary: NmColors.status3xx,
      onTertiary: NmColors.background,
      error: NmColors.statusError,
      onError: NmColors.onStatusError,
      surface: NmColors.background,
      onSurface: NmColors.text,
      onSurfaceVariant: NmColors.textMuted,
      surfaceContainerLowest: NmColors.codePanel,
      surfaceContainerLow: NmColors.surface,
      surfaceContainer: NmColors.surface,
      surfaceContainerHigh: NmColors.surfaceRaised,
      surfaceContainerHighest: NmColors.surfaceRaised,
      outline: NmColors.border,
      outlineVariant: NmColors.border,
      inverseSurface: NmColors.text,
      onInverseSurface: NmColors.background,
      inversePrimary: NmColors.onAccent,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      surfaceTint: Color(0x00000000), // no elevation tint: flat surfaces with thin borders
    );

    final text = NmTypography.textTheme();
    const borderSide = BorderSide(color: NmColors.border, width: NmSizes.borderWidth);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: NmFonts.sansQualified,
      textTheme: text,
      scaffoldBackgroundColor: NmColors.background,
      canvasColor: NmColors.background,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded, // keeps every hit area at least 48dp
      splashFactory: InkRipple.splashFactory,
      splashColor: _a(NmColors.accent, 0.10),
      highlightColor: _a(NmColors.accent, 0.06),
      hoverColor: _a(NmColors.accent, 0.04),
      dividerColor: NmColors.border,
      extensions: [NmTokens.dark],

      // App bar: flat, same colour as the page, left-aligned title.
      appBarTheme: AppBarTheme(
        backgroundColor: NmColors.background,
        foregroundColor: NmColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: NmSpacing.s4,
        titleTextStyle: text.titleLarge,
        iconTheme: const IconThemeData(color: NmColors.text, size: NmSizes.icon),
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: NmColors.background,
        ),
      ),

      // Cards: stats card, call cards, summary card, key/value cards.
      cardTheme: const CardThemeData(
        color: NmColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: NmRadius.cardAll, side: borderSide),
      ),

      dividerTheme: const DividerThemeData(color: NmColors.border, thickness: 1, space: 1),

      iconTheme: const IconThemeData(color: NmColors.text, size: NmSizes.icon),

      // Icon buttons: back, clear all, copy URL, clear search.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: NmColors.text,
          disabledForegroundColor: NmColors.textFaint,
          minimumSize: const Size.square(NmSizes.touchTarget),
          iconSize: NmSizes.icon,
          highlightColor: _a(NmColors.accent, 0.12),
        ),
      ),

      // Search field.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NmColors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        constraints: const BoxConstraints(minHeight: NmSizes.searchHeight),
        hintStyle: text.bodyMedium?.copyWith(color: NmColors.textMuted),
        prefixIconColor: NmColors.textMuted,
        suffixIconColor: NmColors.textMuted,
        border: const OutlineInputBorder(borderRadius: NmRadius.inputAll, borderSide: borderSide),
        enabledBorder: const OutlineInputBorder(borderRadius: NmRadius.inputAll, borderSide: borderSide),
        focusedBorder: const OutlineInputBorder(
          borderRadius: NmRadius.inputAll,
          borderSide: BorderSide(color: NmColors.accent, width: NmSizes.borderWidth),
        ),
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: NmColors.accent,
        selectionColor: _a(NmColors.accent, 0.30),
        selectionHandleColor: NmColors.accent,
      ),

      // Filter chips: All · 2xx · 3xx · 4xx · 5xx · Errors. Selected = lavender outline + tinted fill.
      chipTheme: ChipThemeData(
        showCheckmark: false,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        labelPadding: EdgeInsets.zero,
        color: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? _a(NmColors.accent, NmColors.chipSelectedAlpha) : Colors.transparent,
        ),
        side: WidgetStateBorderSide.resolveWith(
              (s) => BorderSide(color: s.contains(WidgetState.selected) ? NmColors.accent : NmColors.border),
        ),
        labelStyle: WidgetStateTextStyle.resolveWith(
              (s) => text.labelMedium!.copyWith(
            color: s.contains(WidgetState.selected) ? NmColors.accent : NmColors.textMuted,
          ),
        ),
      ),

      // Full-width Request | Response toggle: pill track, selected segment raised.
      segmentedButtonTheme: SegmentedButtonThemeData(
        selectedIcon: const SizedBox.shrink(),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(NmSizes.segmentedHeight)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: const WidgetStatePropertyAll(borderSide),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? NmColors.surfaceRaised : NmColors.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.selected) ? NmColors.text : NmColors.textMuted,
          ),
          overlayColor: WidgetStatePropertyAll(_a(NmColors.accent, 0.06)),
        ),
      ),

      // Tabs under the toggle: lavender text and 2px underline on the selected tab.
      tabBarTheme: TabBarThemeData(
        labelColor: NmColors.accent,
        unselectedLabelColor: NmColors.textMuted,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: text.labelLarge,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: NmColors.accent, width: NmSizes.tabIndicator),
        ),
        dividerColor: NmColors.border,
        dividerHeight: 1,
        tabAlignment: TabAlignment.start,
        labelPadding: const EdgeInsets.symmetric(horizontal: 10),
        overlayColor: WidgetStatePropertyAll(_a(NmColors.accent, 0.08)),
      ),

      // Outlined buttons: "Copy body", "Copy error", "Clear search".
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NmColors.text,
          disabledForegroundColor: NmColors.textFaint,
          side: borderSide,
          shape: const RoundedRectangleBorder(borderRadius: NmRadius.buttonAll),
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          textStyle: text.labelMedium,
          iconSize: NmSizes.iconSm,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: NmColors.accent,
          shape: const RoundedRectangleBorder(borderRadius: NmRadius.buttonAll),
          textStyle: text.labelMedium,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: NmColors.accent,
          foregroundColor: NmColors.onAccent,
          shape: const RoundedRectangleBorder(borderRadius: NmRadius.buttonAll),
          textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // "Copied" snackbar: inverse (light) surface so it stands out on the dark UI.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NmColors.text,
        contentTextStyle: text.bodyMedium?.copyWith(color: NmColors.background, fontWeight: FontWeight.w500),
        actionTextColor: NmColors.onAccent,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(NmSpacing.screen, 0, NmSpacing.screen, 28),
        shape: const RoundedRectangleBorder(borderRadius: NmRadius.inputAll),
      ),

      // Pending spinners.
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: NmColors.accent,
        circularTrackColor: NmColors.borderHover,
      ),

      tooltipTheme: TooltipThemeData(
        decoration: const BoxDecoration(color: NmColors.surfaceRaised, borderRadius: NmRadius.badgeAll),
        textStyle: text.labelSmall?.copyWith(color: NmColors.text),
      ),
    );
  }

  /// Style for the small Pretty | Raw toggle (SegmentedButton): selected segment filled lavender.
  static final ButtonStyle compactToggleStyle = ButtonStyle(
    visualDensity: VisualDensity.compact,
    minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
    shape: const WidgetStatePropertyAll(StadiumBorder()),
    side: const WidgetStatePropertyAll(BorderSide(color: NmColors.border)),
    textStyle: WidgetStatePropertyAll(NmTypography.textTheme().labelMedium),
    backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? NmColors.accent : NmColors.surface,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? NmColors.onAccent : NmColors.textMuted,
    ),
  );

  /// Decoration for the near-black JSON / error panel.
  static const BoxDecoration codePanelDecoration = BoxDecoration(
    color: NmColors.codePanel,
    borderRadius: NmRadius.codePanelAll,
    border: Border.fromBorderSide(BorderSide(color: NmColors.border)),
  );
}