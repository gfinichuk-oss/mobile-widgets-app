import 'package:flutter/material.dart';

/// Єдине місце для "магічних чисел" застосунку (design tokens у коді).
class AppConstants {
  AppConstants._();

  static const String appTitle = 'Mobile Widgets App';

  // Відступи (4/8-pt grid).
  static const double spacingS = 8;
  static const double spacingM = 16;
  static const double spacingL = 24;

  // Радіуси заокруглення.
  static const double radiusM = 12;
  static const double radiusL = 20;

  // Breakpoints для responsive-дизайну.
  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 900;

  // Бізнес-обмеження.
  static const int maxCartItems = 99;

  // Тривалості анімацій / імітації мережі.
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration imageLoadDelay = Duration(milliseconds: 900);
  static const Duration apiLatency = Duration(milliseconds: 700);
}

/// Відповідність рядкових ключів іконкам: модель Product не залежить від UI.
class AppIcons {
  AppIcons._();

  static const Map<String, IconData> _byKey = <String, IconData>{
    'coffee': Icons.coffee,
    'headphones': Icons.headphones,
    'watch': Icons.watch,
    'backpack': Icons.backpack,
    'book': Icons.menu_book,
    'keyboard': Icons.keyboard,
    'camera': Icons.camera_alt,
    'speaker': Icons.speaker,
  };

  static IconData resolve(String key) =>
      _byKey[key] ?? Icons.shopping_bag_outlined;
}
