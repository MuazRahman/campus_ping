/// Centralized 4-point spacing scale.
///
/// Every padding, gap and radius in the app comes from here.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 32;

  /// Gap between notice cards (10 px per the design spec).
  static const double cardGap = 10;

  static const double radiusSm = 8;
  static const double radiusCard = 12;
  static const double radiusPill = 18;

  static const double iconTile = 44;
  static const double iconTileRadius = 12;
  static const double iconSize = 22;

  static const double emptyIconCircle = 88;
  static const double emptyIconSize = 40;

  static const double chipHeight = 32;
  static const double badgeRadius = 6;
}
