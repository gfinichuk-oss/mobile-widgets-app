import 'package:flutter/foundation.dart';

/// Незмінна модель товару.
@immutable
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.iconKey = 'bag',
    this.colorValue = 0xFF3F51B5,
    this.rating = 0,
  })  : assert(price >= 0, 'Ціна не може бути від\'ємною'),
        assert(rating >= 0 && rating <= 5, 'Рейтинг має бути в межах 0..5');

  final String id;
  final String title;
  final String description;

  /// Ціна в гривнях.
  final double price;

  /// Ключ іконки (див. AppIcons) - замість зображення з мережі.
  final String iconKey;

  /// Основний колір "зображення" товару у форматі ARGB.
  final int colorValue;

  /// Рейтинг 0..5.
  final double rating;

  String get formattedPrice => '${price.toStringAsFixed(2)} грн';

  Product copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? iconKey,
    int? colorValue,
    double? rating,
  }) {
    return Product(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      rating: rating ?? this.rating,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      return Product(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        price: (json['price'] as num).toDouble(),
        iconKey: (json['iconKey'] as String?) ?? 'bag',
        colorValue: (json['colorValue'] as int?) ?? 0xFF3F51B5,
        rating: ((json['rating'] as num?) ?? 0).toDouble(),
      );
    } on TypeError {
      throw FormatException('Некоректний JSON товару: $json');
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'rating': rating,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.price == price &&
          other.iconKey == iconKey &&
          other.colorValue == colorValue &&
          other.rating == rating;

  @override
  int get hashCode =>
      Object.hash(id, title, description, price, iconKey, colorValue, rating);

  @override
  String toString() => 'Product(id: $id, title: $title, price: $price)';
}
