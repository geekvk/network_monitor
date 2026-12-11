// Spacing, radius and size constants (4/8 scale) shared by every monitor screen.

import 'package:flutter/widgets.dart';

/// Spacing on the 4/8 scale.
abstract final class NmSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  /// Side margin for every screen.
  static const double screen = 16;
  static const EdgeInsets screenH = EdgeInsets.symmetric(horizontal: screen);
}

/// Corner radii by component type.
abstract final class NmRadius {
  static const double badge = 6;
  static const double button = 10;
  static const double input = 12;
  static const double codePanel = 14;
  static const double card = 16;
  static const double pill = 999;

  static const BorderRadius badgeAll = BorderRadius.all(Radius.circular(badge));
  static const BorderRadius buttonAll = BorderRadius.all(Radius.circular(button));
  static const BorderRadius inputAll = BorderRadius.all(Radius.circular(input));
  static const BorderRadius codePanelAll = BorderRadius.all(Radius.circular(codePanel));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Fixed component sizes.
abstract final class NmSizes {
  static const double touchTarget = 48;
  static const double borderWidth = 1;
  static const double statusEdge = 3; // left edge on call cards
  static const double tabIndicator = 2;

  static const double badgeHeight = 22; // method and status pills
  static const double chipHeight = 40;
  static const double searchHeight = 48;
  static const double segmentedHeight = 48;
  static const double tabHeight = 46;
  static const double statusBlock = 60;
  static const double snackBarHeight = 48;

  static const double iconSm = 14;
  static const double iconMd = 16;
  static const double icon = 20;
  static const double iconLg = 28;
}