import 'package:flutter/foundation.dart';

/// Незмінна модель користувача (immutable state).
///
/// Змінювати дані можна лише через [copyWith] - так AppState завжди
/// отримує новий об'єкт і коректно сповіщає слухачів.
@immutable
class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'Студент',
    this.avatarColor = 0xFF3F51B5,
  });

  final String id;
  final String name;
  final String email;
  final String role;

  /// Колір аватара у форматі ARGB (щоб модель не залежала від Flutter UI).
  final int avatarColor;

  static final RegExp _emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Ініціали для аватара: "Іван Петренко" -> "ІП".
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  static bool isValidEmail(String value) => _emailRegExp.hasMatch(value.trim());

  /// Валідатор для TextFormField: повертає текст помилки або null.
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Вкажіть ім'я";
    }
    if (value.trim().length < 2) {
      return "Ім'я надто коротке";
    }
    return null;
  }

  /// Валідатор для TextFormField: повертає текст помилки або null.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Вкажіть email';
    }
    if (!isValidEmail(value)) {
      return 'Некоректний формат email';
    }
    return null;
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    int? avatarColor,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarColor: avatarColor ?? this.avatarColor,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      return User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: (json['role'] as String?) ?? 'Студент',
        avatarColor: (json['avatarColor'] as int?) ?? 0xFF3F51B5,
      );
    } on TypeError {
      throw FormatException('Некоректний JSON користувача: $json');
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'avatarColor': avatarColor,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          other.id == id &&
          other.name == name &&
          other.email == email &&
          other.role == role &&
          other.avatarColor == avatarColor;

  @override
  int get hashCode => Object.hash(id, name, email, role, avatarColor);

  @override
  String toString() => 'User(id: $id, name: $name, email: $email)';
}
