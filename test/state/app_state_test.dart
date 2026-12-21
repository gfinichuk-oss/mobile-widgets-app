import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/services/product_api.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';

const _p1 = Product(id: 'p-1', title: 'Кава', description: 'd', price: 100);
const _p2 = Product(id: 'p-2', title: 'Чай', description: 'd', price: 80);
const _user = User(id: 'u1', name: 'Іван Петренко', email: 'ivan@example.com');

void main() {
  group('AppState', () {
    late AppState state;
    late int notifications;

    setUp(() {
      state = AppState();
      notifications = 0;
      state.addListener(() => notifications++);
    });

    tearDown(() => state.dispose());

    test('toggleFavorite adds and removes a product', () {
      state.toggleFavorite(_p1);
      expect(state.isFavorite(_p1), isTrue);
      expect(state.favoriteProducts, <Product>[_p1]);

      state.toggleFavorite(_p1);
      expect(state.isFavorite(_p1), isFalse);
      expect(state.favoriteProducts, isEmpty);
      expect(notifications, 2);
    });

    test('favoriteProducts is unmodifiable (immutable updates)', () {
      state.toggleFavorite(_p1);
      final snapshot = state.favoriteProducts;

      expect(() => snapshot.add(_p2), throwsUnsupportedError);

      state.toggleFavorite(_p2);
      expect(snapshot, <Product>[_p1], reason: 'старий знімок не змінюється');
      expect(state.favoriteProducts, <Product>[_p1, _p2]);
    });

    test('addToCart increments counters and notifies', () {
      expect(state.addToCart(_p1), isTrue);
      expect(state.addToCart(_p1), isTrue);
      expect(state.addToCart(_p2), isTrue);

      expect(state.cartItemsCount, 3);
      expect(state.quantityInCart(_p1), 2);
      expect(state.quantityInCart(_p2), 1);
      expect(notifications, 3);
    });

    test('addToCart refuses when the cart is full and sets errorMessage', () {
      final small = AppState(maxCartItems: 2);
      addTearDown(small.dispose);

      expect(small.addToCart(_p1), isTrue);
      expect(small.addToCart(_p2), isTrue);
      expect(small.addToCart(_p1), isFalse);

      expect(small.cartItemsCount, 2);
      expect(small.errorMessage, contains('2'));

      small.clearError();
      expect(small.errorMessage, isNull);
    });

    test('clearCart empties the cart', () {
      state.addToCart(_p1);
      state.clearCart();
      expect(state.cartItemsCount, 0);
    });

    test('rejects products with empty id', () {
      const broken = Product(id: '  ', title: 'x', description: 'd', price: 1);

      expect(() => state.toggleFavorite(broken), throwsArgumentError);
      expect(() => state.addToCart(broken), throwsArgumentError);
      expect(notifications, 0, reason: 'при помилці стан не змінюється');
    });

    test('signIn / signOut / updateUser', () {
      expect(state.currentUser, isNull);

      state.signIn(_user);
      expect(state.currentUser, _user);

      state.updateUser(_user.copyWith(name: 'Петро Іванов'));
      expect(state.currentUser?.name, 'Петро Іванов');

      state.signOut();
      expect(state.currentUser, isNull);
    });

    test('updateUser validates name and email', () {
      expect(
        () => state.updateUser(_user.copyWith(name: '  ')),
        throwsArgumentError,
      );
      expect(
        () => state.updateUser(_user.copyWith(email: 'not-an-email')),
        throwsArgumentError,
      );
      expect(notifications, 0);
    });

    test('toggleTheme switches between dark and light', () {
      expect(state.themeMode, ThemeMode.system);

      state.toggleTheme();
      expect(state.themeMode, ThemeMode.dark);

      state.toggleTheme();
      expect(state.themeMode, ThemeMode.light);
    });
  });

  group('Models', () {
    test('Product JSON round trip', () {
      final restored = Product.fromJson(_p1.toJson());
      expect(restored, _p1);
    });

    test('Product.fromJson throws FormatException on bad data', () {
      expect(
        () => Product.fromJson(<String, dynamic>{'id': 1}),
        throwsFormatException,
      );
    });

    test('User validators', () {
      expect(User.validateName(''), isNotNull);
      expect(User.validateName('Іван'), isNull);
      expect(User.validateEmail('abc'), isNotNull);
      expect(User.validateEmail('a@b.ua'), isNull);
    });
  });

  group('MockProductApi', () {
    test('returns products from JSON contract', () async {
      const api = MockProductApi(latency: Duration.zero);
      final products = await api.fetchProducts();

      expect(products, isNotEmpty);
      expect(products.first.id, 'p-001');
    });

    test('fetchProduct returns one product or 404', () async {
      const api = MockProductApi(latency: Duration.zero);

      expect((await api.fetchProduct('p-002')).id, 'p-002');
      await expectLater(
        api.fetchProduct('missing'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });

    test('shouldFail simulates a 503 error', () async {
      const api = MockProductApi(latency: Duration.zero, shouldFail: true);

      await expectLater(
        api.fetchProducts(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 503)),
      );
    });
  });
}
