import '../data/mock_data.dart';
import '../models/product.dart';
import '../utils/constants.dart';

/// Помилка "мережевого" рівня (HTTP-статус + повідомлення для користувача).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// API-контракт для каталогу товарів (див. docs/API_CONTRACT.md).
///
/// UI залежить лише від цього інтерфейсу, тому mock легко замінити
/// на реальний HTTP-клієнт без змін у віджетах.
abstract interface class ProductApi {
  /// GET /api/v1/products
  Future<List<Product>> fetchProducts();

  /// GET /api/v1/products/{id}
  Future<Product> fetchProduct(String id);
}

/// Реалізація контракту на локальних mock-даних із імітацією затримки/помилок.
class MockProductApi implements ProductApi {
  const MockProductApi({
    this.latency = AppConstants.apiLatency,
    this.shouldFail = false,
  });

  /// Імітація мережевої затримки.
  final Duration latency;

  /// Якщо true - кожен виклик завершується ApiException(503).
  final bool shouldFail;

  @override
  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(latency);
    if (shouldFail) {
      throw const ApiException(
        'Не вдалося завантажити товари. Спробуйте пізніше.',
        statusCode: 503,
      );
    }
    return MockData.productsJson.map(Product.fromJson).toList(growable: false);
  }

  @override
  Future<Product> fetchProduct(String id) async {
    final products = await fetchProducts();
    for (final product in products) {
      if (product.id == id) return product;
    }
    throw ApiException('Товар "$id" не знайдено', statusCode: 404);
  }
}
