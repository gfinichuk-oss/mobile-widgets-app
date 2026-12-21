import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/data/mock_data.dart';
import 'package:mobile_widgets_app/main.dart';
import 'package:mobile_widgets_app/screens/products_screen.dart';
import 'package:mobile_widgets_app/screens/profile_screen.dart';
import 'package:mobile_widgets_app/services/product_api.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';

const _fastApi = MockProductApi(latency: Duration.zero);

Future<AppState> _launch(
  WidgetTester tester, {
  ProductApi api = _fastApi,
  bool signedIn = true,
}) async {
  // Висока "тестова" поверхня, щоб усі елементи списків були видимі для tap().
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final state = AppState(currentUser: signedIn ? MockData.currentUser : null);
  addTearDown(state.dispose);
  await tester.pumpWidget(MyApp(appState: state, productApi: api));
  await tester.pumpAndSettle();
  return state;
}

Future<void> _openTab(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey<String>(key)));
  await tester.pumpAndSettle();
}

Finder _inProducts(Finder matching) =>
    find.descendant(of: find.byType(ProductsScreen), matching: matching);

Finder _inProfile(Finder matching) =>
    find.descendant(of: find.byType(ProfileScreen), matching: matching);

void main() {
  group('Key user flows', () {
    testWidgets('browse catalog -> favorite -> add to cart -> see it in profile',
        (tester) async {
      final state = await _launch(tester);
      final first = MockData.products.first;

      await _openTab(tester, 'nav_products');

      // Каталог завантажився.
      expect(_inProducts(find.text(first.title)), findsOneWidget);

      // Додаємо в обране першу картку.
      await tester.tap(_inProducts(find.byKey(const ValueKey<String>('favorite_button'))).first);
      await tester.pumpAndSettle();
      expect(state.isFavorite(first), isTrue);

      // Кладемо в кошик - бейдж оновлюється.
      await tester.tap(_inProducts(find.text('До кошика')).first);
      await tester.pumpAndSettle();
      expect(state.cartItemsCount, 1);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey<String>('cart_badge')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      // У профілі товар відображається в обраних, лічильники оновилися.
      await _openTab(tester, 'nav_profile');
      expect(_inProfile(find.text(first.title)), findsOneWidget);
      expect(_inProfile(find.text(MockData.currentUser.name)), findsOneWidget);
    });

    testWidgets('"only favorites" filter hides other products', (tester) async {
      final state = await _launch(tester);
      final products = MockData.products;
      state.toggleFavorite(products[1]);

      await _openTab(tester, 'nav_products');
      await tester.tap(find.byKey(const ValueKey<String>('only_favorites_chip')));
      await tester.pumpAndSettle();

      expect(_inProducts(find.text(products[1].title)), findsOneWidget);
      expect(_inProducts(find.text(products[0].title)), findsNothing);
    });

    testWidgets('error state is shown and retry reloads the catalog',
        (tester) async {
      await _launch(tester, api: const MockProductApi(latency: Duration.zero, shouldFail: true));
      await _openTab(tester, 'nav_products');

      expect(find.text('Не вдалося завантажити товари. Спробуйте пізніше.'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('retry_button')), findsOneWidget);

      // Повторний запит знову завершується помилкою, але UI не падає.
      await tester.tap(find.byKey(const ValueKey<String>('retry_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('retry_button')), findsOneWidget);
    });

    testWidgets('edit profile with validation', (tester) async {
      final state = await _launch(tester);
      await _openTab(tester, 'nav_profile');

      await tester.tap(_inProfile(find.text('Редагувати')));
      await tester.pumpAndSettle();

      // Некоректний email не зберігається.
      await tester.enterText(find.byKey(const ValueKey<String>('email_field')), 'wrong');
      await tester.tap(find.byKey(const ValueKey<String>('save_profile_button')));
      await tester.pumpAndSettle();
      expect(find.text('Некоректний формат email'), findsOneWidget);
      expect(state.currentUser?.email, MockData.currentUser.email);

      // Коректні дані зберігаються.
      await tester.enterText(find.byKey(const ValueKey<String>('name_field')), 'Петро Іванов');
      await tester.enterText(find.byKey(const ValueKey<String>('email_field')), 'petro@example.com');
      await tester.tap(find.byKey(const ValueKey<String>('save_profile_button')));
      await tester.pumpAndSettle();

      expect(state.currentUser?.name, 'Петро Іванов');
      expect(state.currentUser?.email, 'petro@example.com');
      expect(_inProfile(find.text('Петро Іванов')), findsOneWidget);
    });

    testWidgets('sign out and sign in again', (tester) async {
      final state = await _launch(tester);
      await _openTab(tester, 'nav_profile');

      await tester.tap(find.byKey(const ValueKey<String>('sign_out_button')));
      await tester.pumpAndSettle();
      expect(state.currentUser, isNull);
      expect(find.byKey(const ValueKey<String>('sign_in_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('sign_in_button')));
      await tester.pumpAndSettle();
      expect(state.currentUser, MockData.currentUser);
    });

    testWidgets('theme toggle switches to dark mode', (tester) async {
      final state = await _launch(tester);

      await tester.tap(find.byKey(const ValueKey<String>('theme_toggle')));
      await tester.pumpAndSettle();

      expect(state.themeMode, ThemeMode.dark);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    });
  });
}
