import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/animated_counter.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppThemes.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

// Звичайний Color (не MaterialColor), щоб порівняння через == було коректним.
const _indigo = Color(0xFF3F51B5);

const _inc = ValueKey<String>('counter_increment');
const _dec = ValueKey<String>('counter_decrement');
const _reset = ValueKey<String>('counter_reset');
const _value = ValueKey<String>('counter_value');
const _label = ValueKey<String>('counter_label');

String _valueText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(_value)).data!;

void main() {
  group('AnimatedCounter Tests', () {
    testWidgets('shows initial value', (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter(initialValue: 5)));
      await tester.pumpAndSettle();

      expect(_valueText(tester), '5');
      expect(find.text('5 / 100'), findsOneWidget);
    });

    testWidgets('increments and decrements', (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter()));

      await tester.tap(find.byKey(_inc));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_inc));
      await tester.pumpAndSettle();
      expect(_valueText(tester), '2');

      await tester.tap(find.byKey(_dec));
      await tester.pumpAndSettle();
      expect(_valueText(tester), '1');
    });

    testWidgets('never goes below zero', (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter()));

      await tester.tap(find.byKey(_dec));
      await tester.pumpAndSettle();

      expect(_valueText(tester), '0');
    });

    testWidgets('never exceeds maxValue', (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter(maxValue: 2)));

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(_inc));
        await tester.pumpAndSettle();
      }

      expect(_valueText(tester), '2');
      expect(tester.widget<Text>(find.byKey(_label)).data, '2 / 2');
    });

    testWidgets('color transitions to success color at max', (tester) async {
      await tester.pumpWidget(
        _wrap(const AnimatedCounter(maxValue: 1, primaryColor: _indigo)),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(_value)).style?.color, _indigo);

      await tester.tap(find.byKey(_inc));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(_value)).style?.color,
        AppColors.success,
      );

      // Зменшення повертає базовий колір.
      await tester.tap(find.byKey(_dec));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(_value)).style?.color, _indigo);
    });

    testWidgets('scale animation pulses on change and settles at 1.0',
        (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_inc));
      await tester.pump(); // перший кадр
      await tester.pump(const Duration(milliseconds: 75)); // ~середина 1-ї фази

      final during = tester
          .widget<Transform>(find.byKey(const ValueKey<String>('counter_scale')))
          .transform
          .getMaxScaleOnAxis();
      expect(during, greaterThan(1.0));

      await tester.pumpAndSettle();
      final after = tester
          .widget<Transform>(find.byKey(const ValueKey<String>('counter_scale')))
          .transform
          .getMaxScaleOnAxis();
      expect(after, closeTo(1.0, 0.001));
    });

    testWidgets('progress indicator reflects value after animation',
        (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter(maxValue: 4)));

      await tester.tap(find.byKey(_inc));
      await tester.pumpAndSettle();

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey<String>('counter_progress')),
      );
      expect(indicator.value, closeTo(0.25, 0.001));
    });

    testWidgets('reset returns to zero', (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter(initialValue: 3)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(_reset));
      await tester.pumpAndSettle();

      expect(_valueText(tester), '0');
    });

    testWidgets('didUpdateWidget applies new initialValue',
        (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedCounter(initialValue: 2)));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _wrap(const AnimatedCounter(initialValue: 7, maxValue: 10)),
      );
      await tester.pumpAndSettle();
      expect(_valueText(tester), '7');
    });

    testWidgets('didUpdateWidget clamps value when maxValue shrinks',
        (tester) async {
      await tester.pumpWidget(
        _wrap(const AnimatedCounter(initialValue: 2, maxValue: 10)),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(_inc));
        await tester.pumpAndSettle();
      }
      expect(_valueText(tester), '7');

      // initialValue не змінився, а maxValue став меншим за поточне значення.
      await tester.pumpWidget(
        _wrap(const AnimatedCounter(initialValue: 2, maxValue: 5)),
      );
      await tester.pumpAndSettle();
      expect(_valueText(tester), '5');
    });

    test('asserts on invalid configuration', () {
      expect(
        // ignore: prefer_const_constructors
        () => AnimatedCounter(maxValue: 0),
        throwsAssertionError,
      );
      expect(
        // ignore: prefer_const_constructors
        () => AnimatedCounter(initialValue: 11, maxValue: 10),
        throwsAssertionError,
      );
    });
  });
}
