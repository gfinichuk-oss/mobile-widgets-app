import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Семантичні кольори, яких немає в ColorScheme.
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF3F51B5);
  static const Color success = Color(0xFF2E7D32);
}

/// ThemeExtension: дозволяє стилізувати ProfileWidget через Theme
/// (`ThemeData(extensions: [ProfileWidgetTheme(...)])`) без зміни коду віджета.
@immutable
class ProfileWidgetTheme extends ThemeExtension<ProfileWidgetTheme> {
  const ProfileWidgetTheme({
    required this.backgroundColor,
    required this.borderRadius,
    required this.avatarRadius,
    required this.compactAvatarRadius,
  });

  /// Значення за замовчуванням, похідні від ColorScheme.
  factory ProfileWidgetTheme.fromScheme(ColorScheme scheme) {
    return ProfileWidgetTheme(
      backgroundColor: scheme.secondaryContainer,
      borderRadius: 20,
      avatarRadius: 44,
      compactAvatarRadius: 22,
    );
  }

  final Color backgroundColor;
  final double borderRadius;
  final double avatarRadius;
  final double compactAvatarRadius;

  @override
  ProfileWidgetTheme copyWith({
    Color? backgroundColor,
    double? borderRadius,
    double? avatarRadius,
    double? compactAvatarRadius,
  }) {
    return ProfileWidgetTheme(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderRadius: borderRadius ?? this.borderRadius,
      avatarRadius: avatarRadius ?? this.avatarRadius,
      compactAvatarRadius: compactAvatarRadius ?? this.compactAvatarRadius,
    );
  }

  @override
  ProfileWidgetTheme lerp(
    ThemeExtension<ProfileWidgetTheme>? other,
    double t,
  ) {
    if (other is! ProfileWidgetTheme) return this;
    return ProfileWidgetTheme(
      backgroundColor:
          Color.lerp(backgroundColor, other.backgroundColor, t) ?? backgroundColor,
      borderRadius: lerpDouble(borderRadius, other.borderRadius, t) ?? borderRadius,
      avatarRadius: lerpDouble(avatarRadius, other.avatarRadius, t) ?? avatarRadius,
      compactAvatarRadius:
          lerpDouble(compactAvatarRadius, other.compactAvatarRadius, t) ??
              compactAvatarRadius,
    );
  }
}

/// Світла та темна теми Material 3.
class AppThemes {
  AppThemes._();

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(centerTitle: false),
      extensions: <ThemeExtension<dynamic>>[
        ProfileWidgetTheme.fromScheme(scheme),
      ],
    );
  }
}
