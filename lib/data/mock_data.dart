import '../models/product.dart';
import '../models/user.dart';

/// Демонстраційні дані (замість реального бекенду).
class MockData {
  MockData._();

  static const User currentUser = User(
    id: 'u-001',
    name: 'Іван Петренко',
    email: 'ivan.petrenko@example.com',
    role: 'Студент',
    avatarColor: 0xFF3F51B5,
  );

  /// "Сира" відповідь API у форматі JSON (див. docs/API_CONTRACT.md).
  static final List<Map<String, dynamic>> productsJson = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'p-001',
      'title': 'Кава в зернах',
      'description': 'Свіжообсмажена арабіка, 1 кг',
      'price': 420,
      'iconKey': 'coffee',
      'colorValue': 0xFF6D4C41,
      'rating': 4.7,
    },
    <String, dynamic>{
      'id': 'p-002',
      'title': 'Бездротові навушники',
      'description': 'Шумозаглушення, до 30 годин роботи',
      'price': 2499,
      'iconKey': 'headphones',
      'colorValue': 0xFF3949AB,
      'rating': 4.5,
    },
    <String, dynamic>{
      'id': 'p-003',
      'title': 'Смарт-годинник',
      'description': 'Кроки, пульс та сповіщення на зап\'ясті',
      'price': 3199,
      'iconKey': 'watch',
      'colorValue': 0xFF00897B,
      'rating': 4.3,
    },
    <String, dynamic>{
      'id': 'p-004',
      'title': 'Міський рюкзак',
      'description': 'Водостійкий, відділ для ноутбука 15"',
      'price': 1290,
      'iconKey': 'backpack',
      'colorValue': 0xFFF4511E,
      'rating': 4.6,
    },
    <String, dynamic>{
      'id': 'p-005',
      'title': 'Збірник задач з Dart',
      'description': 'Практикум з віджетів та асинхронності',
      'price': 650,
      'iconKey': 'book',
      'colorValue': 0xFF8E24AA,
      'rating': 4.8,
    },
    <String, dynamic>{
      'id': 'p-006',
      'title': 'Механічна клавіатура',
      'description': 'Hot-swap перемикачі, RGB-підсвітка',
      'price': 2890,
      'iconKey': 'keyboard',
      'colorValue': 0xFF546E7A,
      'rating': 4.4,
    },
    <String, dynamic>{
      'id': 'p-007',
      'title': 'Екшн-камера',
      'description': '4K, 60 кадрів/с, водостійка до 10 м',
      'price': 4590,
      'iconKey': 'camera',
      'colorValue': 0xFFC62828,
      'rating': 4.2,
    },
    <String, dynamic>{
      'id': 'p-008',
      'title': 'Bluetooth-колонка',
      'description': 'Захист IP67, 12 годин музики',
      'price': 1799,
      'iconKey': 'speaker',
      'colorValue': 0xFF2E7D32,
      'rating': 4.1,
    },
  ];

  static List<Product> get products =>
      productsJson.map(Product.fromJson).toList(growable: false);
}
