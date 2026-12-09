import 'package:flutter/material.dart';

/// Centralized typography.
///
/// The fallback list preserves Bangla glyph coverage on every platform;
/// Bengali never clips because line heights are generous.
abstract final class AppTypography {
  static const List<String> fontFallback = <String>[
    'Noto Sans Bengali',
    'Noto Sans Bengali UI',
    'Noto Sans',
    'Segoe UI',
    'Roboto',
  ];

  static TextTheme textTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      // Screen title
      headlineSmall: _style(
        size: 22,
        weight: FontWeight.w700,
        color: primaryText,
        height: 1.25,
      ),
      // Notice title (unread emphasis is applied by the card)
      titleMedium: _style(
        size: 15,
        weight: FontWeight.w600,
        color: primaryText,
        height: 1.35,
      ),
      // Emphasis-free variant used for read notices
      titleSmall: _style(
        size: 15,
        weight: FontWeight.w400,
        color: primaryText,
        height: 1.35,
      ),
      // Full notice body
      bodyMedium: _style(
        size: 14,
        weight: FontWeight.w400,
        color: primaryText,
        height: 1.55,
      ),
      // Metadata
      bodySmall: _style(
        size: 12,
        weight: FontWeight.w400,
        color: secondaryText,
        height: 1.4,
      ),
      // Filter labels & buttons
      labelLarge: _style(
        size: 13,
        weight: FontWeight.w600,
        color: primaryText,
        height: 1.3,
      ),
      labelMedium: _style(
        size: 13,
        weight: FontWeight.w500,
        color: secondaryText,
        height: 1.3,
      ),
      // Badge
      labelSmall: _style(
        size: 11,
        weight: FontWeight.w700,
        color: primaryText,
        height: 1.2,
      ),
      // Empty / error headings
      titleLarge: _style(
        size: 16,
        weight: FontWeight.w700,
        color: primaryText,
        height: 1.35,
      ),
    );
  }

  static TextStyle _style({
    required double size,
    required FontWeight weight,
    required Color color,
    required double height,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontFamilyFallback: fontFallback,
    );
  }
}
