import 'package:flutter/material.dart';

/// Centralized semantic color tokens.
///
/// Widgets must never hardcode colors - they read this extension from the
/// active [ThemeData]; see the `colors` getter below.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.unreadSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.card,
    required this.outline,
    required this.error,
    required this.errorSurface,
    required this.snackbarBackground,
    required this.snackbarAction,
    required this.skeletonBase,
  });

  final Color primary;
  final Color onPrimary;
  final Color unreadSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color card;
  final Color outline;
  final Color error;
  final Color errorSurface;
  final Color snackbarBackground;
  final Color snackbarAction;
  final Color skeletonBase;

  /// Light palette based on the assessment brief.
  ///
  /// The starting tokens in the brief use a very pale secondary grey and a
  /// white background with white cards. Both made read notices and metadata
  /// look washed out, so the secondary grey is darkened to pass WCAG AA on
  /// every light surface, the page background is slightly tinted, and the card
  /// border is strengthened. The brand cyan stays unchanged.
  static const AppColors light = AppColors(
    primary: Color(0xFF0891B2),
    onPrimary: Color(0xFFFFFFFF),
    unreadSurface: Color(0xFFE6F6FA),
    textPrimary: Color(0xFF0F2530),
    textSecondary: Color(0xFF5B6B76),
    background: Color(0xFFF2F5F7),
    card: Color(0xFFFFFFFF),
    outline: Color(0xFFD6E0E7),
    error: Color(0xFFE5484D),
    errorSurface: Color(0xFFFDECEC),
    snackbarBackground: Color(0xFF0F2530),
    snackbarAction: Color(0xFFF5A623),
    skeletonBase: Color(0xFFE3EAF0),
  );

  /// Dark counterparts tuned for contrast and a cyan-tinted unread surface.
  static const AppColors dark = AppColors(
    primary: Color(0xFF29B6D8),
    onPrimary: Color(0xFF04222B),
    unreadSurface: Color(0xFF0E2A33),
    textPrimary: Color(0xFFE6EDF1),
    textSecondary: Color(0xFF93A1AC),
    background: Color(0xFF0F1518),
    card: Color(0xFF16232A),
    outline: Color(0xFF2A3A44),
    error: Color(0xFFFF6B6E),
    errorSurface: Color(0xFF35201F),
    snackbarBackground: Color(0xFF1D2B32),
    snackbarAction: Color(0xFFF5B949),
    skeletonBase: Color(0xFF223038),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? unreadSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? card,
    Color? outline,
    Color? error,
    Color? errorSurface,
    Color? snackbarBackground,
    Color? snackbarAction,
    Color? skeletonBase,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      unreadSurface: unreadSurface ?? this.unreadSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      card: card ?? this.card,
      outline: outline ?? this.outline,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
      skeletonBase: skeletonBase ?? this.skeletonBase,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      unreadSurface: Color.lerp(unreadSurface, other.unreadSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSurface: Color.lerp(errorSurface, other.errorSurface, t)!,
      snackbarBackground: Color.lerp(
        snackbarBackground,
        other.snackbarBackground,
        t,
      )!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  /// Active semantic palette for the current theme.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
