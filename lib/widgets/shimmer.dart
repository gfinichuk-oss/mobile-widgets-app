import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Skeleton-заглушка з ефектом "shimmer" (градієнт, що ковзає зліва направо).
///
/// Показується замість контенту, поки він завантажується.
/// Розмір задається через [width]/[height] або жорсткими constraints батька
/// (наприклад, у `AspectRatio` + `double.infinity`).
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppConstants.radiusM),
    ),
  });

  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final base = onSurface.withAlpha(25);
    final highlight = onSurface.withAlpha(70);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[base, highlight, base],
                  stops: const <double>[0.1, 0.5, 0.9],
                  transform: _SlidingGradientTransform(_controller.value * 2 - 1),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Зсуває градієнт по горизонталі на частку ширини (від -1 до 1).
class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
  }
}
