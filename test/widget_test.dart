// Smoke test: застосунок запускається й показує головний екран.
// (Файл потрібен ще й тому, що `flutter create .` не створить власний
// шаблонний widget_test.dart, який посилається на лічильник за замовчуванням.)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/main.dart';
import 'package:mobile_widgets_app/services/product_api.dart';

void main() {
  testWidgets('App starts on the showcase screen', (tester) async {
    await tester.pumpWidget(
      const MyApp(productApi: MockProductApi(latency: Duration.zero)),
    );
    await tester.pumpAndSettle();

    expect(find.text('CustomButton'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
