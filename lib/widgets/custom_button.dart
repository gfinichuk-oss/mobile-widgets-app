import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Візуальні варіанти кнопки.
enum CustomButtonStyle {
  primary,
  secondary,
  danger,
  outline,
}

/// Універсальна кнопка (StatelessWidget): 4 стилі, іконка, стан завантаження.
///
/// Колір береться з `Theme.of(context).colorScheme`, тому кнопка
/// автоматично підлаштовується під світлу/темну тему.
///
/// Приклад використання:
/// ```dart
/// CustomButton(
///   text: 'Зберегти',
///   style: CustomButtonStyle.primary,
///   icon: Icon(Icons.save),
///   isLoading: isSaving,
///   onPressed: save,
/// )
/// ```
/// `onPressed == null` робить кнопку вимкненою (напівпрозорою).
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = CustomButtonStyle.primary,
    this.icon,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final CustomButtonStyle style;
  final Widget? icon;
  final bool isLoading;

  bool get _isInteractive => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final Color background;
    final Color foreground;
    switch (style) {
      case CustomButtonStyle.primary:
        background = scheme.primary;
        foreground = scheme.onPrimary;
      case CustomButtonStyle.secondary:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
      case CustomButtonStyle.danger:
        background = scheme.error;
        foreground = scheme.onError;
      case CustomButtonStyle.outline:
        background = Colors.transparent;
        foreground = scheme.primary;
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusM),
    );
    const minimumSize = Size(64, 48);
    final callback = _isInteractive ? onPressed : null;

    final content = _ButtonContent(
      text: text,
      icon: icon,
      isLoading: isLoading,
      color: foreground,
    );

    final Widget button;
    if (style == CustomButtonStyle.outline) {
      button = OutlinedButton(
        onPressed: callback,
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          disabledForegroundColor: foreground,
          minimumSize: minimumSize,
          shape: shape,
          side: BorderSide(color: foreground),
        ),
        child: content,
      );
    } else {
      button = ElevatedButton(
        onPressed: callback,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground,
          elevation: style == CustomButtonStyle.secondary ? 0 : 1,
          minimumSize: minimumSize,
          shape: shape,
        ),
        child: content,
      );
    }

    // Під час завантаження кнопка заблокована, але виглядає "активною";
    // справді вимкнена кнопка (onPressed == null) - напівпрозора.
    final isDimmed = onPressed == null && !isLoading;
    return Opacity(opacity: isDimmed ? 0.5 : 1, child: button);
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.text,
    required this.icon,
    required this.isLoading,
    required this.color,
  });

  final String text;
  final Widget? icon;
  final bool isLoading;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final Widget? leading;
    if (isLoading) {
      leading = SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    } else if (icon != null) {
      leading = IconTheme(
        data: IconThemeData(color: color, size: 18),
        child: icon!,
      );
    } else {
      leading = null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          leading,
          const SizedBox(width: AppConstants.spacingS),
        ],
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
