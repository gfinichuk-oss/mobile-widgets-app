import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/custom_button.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppThemes.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('should render text correctly', (tester) async {
      await tester.pumpWidget(
        _wrap(CustomButton(text: 'Зберегти', onPressed: () {})),
      );

      expect(find.text('Зберегти'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(CustomButton(text: 'Натисни', onPressed: () => taps++)),
      );

      await tester.tap(find.byType(CustomButton));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('should show loading state', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          CustomButton(text: 'Зберегти', isLoading: true, onPressed: () => taps++),
        ),
      );

      // Індикатор завантаження анімується безкінечно - pump(), а не pumpAndSettle().
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(CustomButton));
      await tester.pump();

      expect(taps, 0, reason: 'у стані loading натискання ігноруються');
    });

    testWidgets('should be disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(_wrap(const CustomButton(text: 'Вимкнено')));

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNull);

      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(CustomButton),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, 0.5);
    });

    testWidgets('should show icon when provided and not loading', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CustomButton(
            text: 'З іконкою',
            icon: const Icon(Icons.save),
            onPressed: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.save), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('outline style uses OutlinedButton', (tester) async {
      await tester.pumpWidget(
        _wrap(
          CustomButton(
            text: 'Outline',
            style: CustomButtonStyle.outline,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    for (final style in CustomButtonStyle.values) {
      testWidgets('renders style ${style.name} without errors', (tester) async {
        await tester.pumpWidget(
          _wrap(CustomButton(text: style.name, style: style, onPressed: () {})),
        );

        expect(find.text(style.name), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
