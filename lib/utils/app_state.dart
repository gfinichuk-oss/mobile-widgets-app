import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/user.dart';
import 'constants.dart';

/// Єдине джерело правди (single source of truth) для глобального стану:
/// обране, кошик, поточний користувач, тема.
///
/// Принципи:
///  * стан змінюється лише методами цього класу;
///  * колекції оновлюються імутабельно (створюється нова колекція);
///  * зовнішній код отримує лише незмінні "копії для читання";
///  * некоректні дані відхиляються (ArgumentError) або повертають false.
class AppState extends ChangeNotifier {
  AppState({
    User? currentUser,
    ThemeMode themeMode = ThemeMode.system,
    int maxCartItems = AppConstants.maxCartItems,
  })  : _currentUser = currentUser,
        _themeMode = themeMode,
        _maxCartItems = maxCartItems;

  List<Product> _favoriteProducts = const <Product>[];
  Map<String, int> _cart = const <String, int>{};
  User? _currentUser;
  ThemeMode _themeMode;
  String? _errorMessage;
  final int _maxCartItems;

  // ---------------------------------------------------------------- getters

  /// Незмінний список обраного.
  List<Product> get favoriteProducts => List<Product>.unmodifiable(_favoriteProducts);

  User? get currentUser => _currentUser;

  ThemeMode get themeMode => _themeMode;

  /// Загальна кількість одиниць товарів у кошику.
  int get cartItemsCount => _cart.values.fold<int>(0, (sum, qty) => sum + qty);

  /// Текст останньої помилки бізнес-логіки (або null).
  String? get errorMessage => _errorMessage;

  bool isFavorite(Product product) =>
      _favoriteProducts.any((item) => item.id == product.id);

  int quantityInCart(Product product) => _cart[product.id] ?? 0;

  // ---------------------------------------------------------------- actions

  /// Додає товар в обране або прибирає, якщо він уже там.
  void toggleFavorite(Product product) {
    _validate(product);
    if (isFavorite(product)) {
      _favoriteProducts = _favoriteProducts
          .where((item) => item.id != product.id)
          .toList(growable: false);
    } else {
      _favoriteProducts = <Product>[..._favoriteProducts, product];
    }
    notifyListeners();
  }

  /// Додає одиницю товару в кошик.
  /// Повертає false (і заповнює [errorMessage]), якщо кошик заповнений.
  bool addToCart(Product product) {
    _validate(product);
    if (cartItemsCount >= _maxCartItems) {
      _errorMessage = 'Кошик заповнений (максимум $_maxCartItems товарів)';
      notifyListeners();
      return false;
    }
    _cart = <String, int>{..._cart, product.id: quantityInCart(product) + 1};
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart = const <String, int>{};
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void signIn(User user) {
    _currentUser = user;
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    notifyListeners();
  }

  /// Оновлює профіль; відхиляє порожнє ім'я та некоректний email.
  void updateUser(User user) {
    if (user.name.trim().isEmpty) {
      throw ArgumentError.value(user.name, 'user.name', "Ім'я не може бути порожнім");
    }
    if (!User.isValidEmail(user.email)) {
      throw ArgumentError.value(user.email, 'user.email', 'Некоректний email');
    }
    _currentUser = user;
    notifyListeners();
  }

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  // ---------------------------------------------------------------- helpers

  void _validate(Product product) {
    if (product.id.trim().isEmpty) {
      throw ArgumentError.value(
        product.id,
        'product.id',
        'Ідентифікатор товару не може бути порожнім',
      );
    }
  }
}

/// Надає [AppState] дереву віджетів і перебудовує залежних споживачів
/// при кожному notifyListeners() (InheritedNotifier).
///
/// Використання: `final state = AppStateScope.of(context);`
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope не знайдено вище в дереві віджетів');
    return scope!.notifier!;
  }
}
