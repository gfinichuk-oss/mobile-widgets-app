import 'package:flutter/material.dart';

/// Додає "bounce"-ефект будь-якому віджету: при натисканні дочірній
/// елемент швидко стискається, а при відпусканні пружно повертається.
///
/// Реалізовано через [Listener], тому внутрішня кнопка продовжує
/// самостійно обробляти tap (жести не перехоплюються).
///
/// ```dart
/// TapScale(child: IconButton(onPressed: () {}, icon: Icon(Icons.add)))
/// ```
class TapScale extends StatefulWidget {
  const TapScale({
    super.key,
    required this.child,
    this.pressedScale = 0.88,
  });

  final Widget child;

  /// Масштаб у натиснутому стані (0 < значення < 1).
  final double pressedScale;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 450),
        curve: _pressed ? Curves.easeOut : Curves.elasticOut,
        child: widget.child,
      ),
    );
  }
}
