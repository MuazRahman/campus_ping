import 'package:campus_ping/app/theme/app_colors.dart';
import 'package:campus_ping/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG relative-contrast ratio between two opaque colors.
double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('light and dark themes expose their semantic palettes', () {
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.light.background);
  });

  test('unread surface stays distinct from background in both themes', () {
    expect(AppColors.light.unreadSurface, isNot(AppColors.light.background));
    expect(AppColors.light.unreadSurface, isNot(AppColors.light.card));
    expect(AppColors.light.card, isNot(AppColors.light.background));
    expect(AppColors.dark.unreadSurface, isNot(AppColors.dark.background));
    expect(AppColors.dark.unreadSurface, isNot(AppColors.dark.card));
  });

  test('light secondary text meets WCAG AA on every surface', () {
    for (final surface in <Color>[
      AppColors.light.background,
      AppColors.light.card,
      AppColors.light.unreadSurface,
    ]) {
      expect(
        _contrast(AppColors.light.textSecondary, surface),
        greaterThanOrEqualTo(4.5),
        reason: 'secondary text on $surface',
      );
    }
  });

  test('light primary text and card borders stay readable', () {
    expect(
      _contrast(AppColors.light.textPrimary, AppColors.light.card),
      greaterThanOrEqualTo(7),
    );
    // The border is a boundary cue; it must be visible against a white card
    // rather than disappearing into it.
    expect(
      _contrast(AppColors.light.outline, AppColors.light.card),
      greaterThanOrEqualTo(1.3),
    );
  });

  test('typography uses the specified hierarchy', () {
    final textTheme = AppTheme.light.textTheme;
    expect(textTheme.headlineSmall?.fontSize, 22);
    expect(textTheme.headlineSmall?.fontWeight, FontWeight.w700);
    expect(textTheme.titleMedium?.fontSize, 15);
    expect(textTheme.bodySmall?.fontSize, 12);
    expect(textTheme.labelSmall?.fontSize, 11);
  });

  test('snackbar theme uses the dark navy surface and amber action', () {
    final theme = AppTheme.light;
    expect(
      theme.snackBarTheme.backgroundColor,
      AppColors.light.snackbarBackground,
    );
    expect(theme.snackBarTheme.actionTextColor, AppColors.light.snackbarAction);
    expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
  });

  test('primary color matches the assessment palette', () {
    expect(AppColors.light.primary, const Color(0xFF0891B2));
    expect(AppColors.light.unreadSurface, const Color(0xFFE6F6FA));
    expect(AppColors.light.textPrimary, const Color(0xFF0F2530));
    expect(AppColors.light.error, const Color(0xFFE5484D));
  });
}
