import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../utils/themes.dart';
import 'tap_scale.dart';

/// Анімований лічильник (StatefulWidget).
///
/// Анімації:
///  1. **Scale** - число "пульсує" (1.0 -> 1.3 -> 1.0) при кожній зміні;
///  2. **Color transition** - при досягненні [maxValue] колір плавно
///     змінюється на [AppColors.success], а при зменшенні - повертається;
///  3. **Bounce** - кнопки +/-/скидання пружно стискаються при натисканні
///     (див. [TapScale]);
///  4. **Progress** - лінійний індикатор плавно доїжджає до нової позиції
///     (TweenAnimationBuilder).
///
/// Приклад:
/// ```dart
/// AnimatedCounter(
///   initialValue: 3,
///   maxValue: 10,
///   animationDuration: Duration(milliseconds: 400),
///   primaryColor: Colors.indigo,
/// )
/// ```
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    super.key,
    this.initialValue = 0,
    this.maxValue = 100,
    this.animationDuration = const Duration(milliseconds: 300),
    this.primaryColor,
  })  : assert(maxValue > 0, 'maxValue має бути більшим за 0'),
        assert(
          initialValue >= 0 && initialValue <= maxValue,
          'initialValue має бути в межах 0..maxValue',
        );

  final int initialValue;
  final int maxValue;
  final Duration animationDuration;

  /// Базовий колір; за замовчуванням - `colorScheme.primary`.
  final Color? primaryColor;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with TickerProviderStateMixin {
  /// Керує "пульсацією" числа.
  late AnimationController _controller;
  late Animation<double> _animation;

  /// Керує переходом кольору (0 - базовий, 1 - колір максимуму).
  late AnimationController _colorController;

  late int _value;

  // ------------------------------------------------------------- lifecycle

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );
    _animation = _buildScale(_controller);
    _colorController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      value: _value >= widget.maxValue ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
      _colorController.duration = widget.animationDuration;
    }

    var newValue = _value;
    if (oldWidget.initialValue != widget.initialValue) {
      newValue = widget.initialValue;
    }
    // maxValue міг стати меншим за поточне значення.
    if (newValue > widget.maxValue) {
      newValue = widget.maxValue;
    }
    if (newValue != _value ||
        oldWidget.maxValue != widget.maxValue) {
      _value = newValue;
      _syncColor(animate: true);
    }
  }

  @override
  void dispose() {
    // Контролери обов'язково звільняються, інакше ticker "протече".
    _controller.dispose();
    _colorController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- behaviour

  Animation<double> _buildScale(AnimationController controller) {
    return TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(controller);
  }

  void _syncColor({required bool animate}) {
    final atMax = _value >= widget.maxValue;
    if (!animate) {
      _colorController.value = atMax ? 1 : 0;
    } else if (atMax) {
      _colorController.forward();
    } else {
      _colorController.reverse();
    }
  }

  void _change(int delta) {
    final next = (_value + delta).clamp(0, widget.maxValue).toInt();
    if (next == _value) return;
    setState(() => _value = next);
    _controller.forward(from: 0);
    _syncColor(animate: true);
  }

  void _reset() {
    if (_value == 0) return;
    setState(() => _value = 0);
    _controller.forward(from: 0);
    _syncColor(animate: true);
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseColor = widget.primaryColor ?? theme.colorScheme.primary;
    final progress = _value / widget.maxValue;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_controller, _colorController]),
      builder: (context, _) {
        final color = Color.lerp(
              baseColor,
              AppColors.success,
              _colorController.value,
            ) ??
            baseColor;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Transform.scale(
              key: const ValueKey<String>('counter_scale'),
              scale: _animation.value,
              child: Text(
                '$_value',
                key: const ValueKey<String>('counter_value'),
                style: theme.textTheme.displayMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              '$_value / ${widget.maxValue}',
              key: const ValueKey<String>('counter_label'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppConstants.spacingS),
            SizedBox(
              width: 220,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: widget.animationDuration,
                curve: Curves.easeInOut,
                builder: (context, animatedProgress, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      key: const ValueKey<String>('counter_progress'),
                      value: animatedProgress,
                      minHeight: 8,
                      color: color,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TapScale(
                  child: IconButton.filled(
                    key: const ValueKey<String>('counter_decrement'),
                    tooltip: 'Зменшити',
                    style: IconButton.styleFrom(backgroundColor: color),
                    onPressed: () => _change(-1),
                    icon: const Icon(Icons.remove),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingS),
                TapScale(
                  child: IconButton.outlined(
                    key: const ValueKey<String>('counter_reset'),
                    tooltip: 'Скинути',
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingS),
                TapScale(
                  child: IconButton.filled(
                    key: const ValueKey<String>('counter_increment'),
                    tooltip: 'Збільшити',
                    style: IconButton.styleFrom(backgroundColor: color),
                    onPressed: () => _change(1),
                    icon: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
