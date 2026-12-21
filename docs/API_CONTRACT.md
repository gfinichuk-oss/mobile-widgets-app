# API contract

Застосунок працює з mock-даними, але UI залежить лише від інтерфейсу [`ProductApi`](../lib/services/product_api.dart). Нижче - контракт, який має виконувати і mock, і реальний бекенд. Заміна реалізації не вимагає змін у віджетах.

## Інтерфейс (Dart)

```dart
abstract interface class ProductApi {
  Future<List<Product>> fetchProducts();        // GET /api/v1/products
  Future<Product> fetchProduct(String id);      // GET /api/v1/products/{id}
}
```

Помилки: `ApiException(message, {statusCode})`. Некоректний JSON → `FormatException`.

## Endpoints

### `GET /api/v1/products`

**200 OK**

```json
[
  {
    "id": "p-001",
    "title": "Кава в зернах",
    "description": "Свіжообсмажена арабіка, 1 кг",
    "price": 420,
    "iconKey": "coffee",
    "colorValue": 4285353025,
    "rating": 4.7
  }
]
```

**503 Service Unavailable** - mock імітує через `MockProductApi(shouldFail: true)`

```json
{ "message": "Не вдалося завантажити товари. Спробуйте пізніше." }
```

UI: показує повідомлення та кнопку «Спробувати ще раз».

### `GET /api/v1/products/{id}`

| Код | Значення | Тіло |
|---|---|---|
| 200 | товар знайдено | об'єкт `Product` |
| 404 | товар не існує | `{ "message": "Товар \"<id>\" не знайдено" }` |

## Схема `Product`

| Поле | Тип | Обов'язкове | Обмеження |
|---|---|---|---|
| `id` | string | так | непорожній (`AppState` відхиляє порожній `id`) |
| `title` | string | так | |
| `description` | string | так | |
| `price` | number | так | ≥ 0, гривні |
| `iconKey` | string | ні (`"bag"`) | ключ із `AppIcons`: `coffee`, `headphones`, `watch`, `backpack`, `book`, `keyboard`, `camera`, `speaker` |
| `colorValue` | integer | ні | колір ARGB, наприклад `0xFF3949AB` |
| `rating` | number | ні (0) | 0…5 |

## Схема `User`

| Поле | Тип | Обов'язкове | Обмеження |
|---|---|---|---|
| `id` | string | так | |
| `name` | string | так | ≥ 2 символи |
| `email` | string | так | формат `x@y.z` |
| `role` | string | ні (`"Студент"`) | |
| `avatarColor` | integer | ні | ARGB |

## Бізнес-правила (клієнтські)

| Правило | Поведінка |
|---|---|
| Максимум 99 одиниць у кошику | `addToCart` → `false`, `AppState.errorMessage` |
| Некоректний email/порожнє ім'я профілю | `User.validateName/validateEmail` у формі; `AppState.updateUser` → `ArgumentError` |
| Порожній `product.id` | `ArgumentError` |
