# mobile-widgets-app

Практична робота 5 з дисципліни «Програмування для мобільних платформ» - **розробка custom віджетів у Flutter**.

**Автор:** Фінічук Григорій Леонідович, група АЛК-43

| Артефакт | Посилання |
|---|---|
| GitHub repository | https://github.com/gfinichuk-oss/mobile-widgets-app |
| Live demo (Flutter Web) | https://gfinichuk-oss.github.io/mobile-widgets-app/ |
| Відео-демонстрація | _вставити YouTube/Vimeo посилання_ |
| Design system (Figma) | https://www.figma.com/design/eeBocKmyLqYkLtZxCfR5fS (перед подачею: Share → Anyone with the link can view) |
| Діаграми (draw.io / Miro) | [`docs/diagrams/architecture.drawio`](docs/diagrams/architecture.drawio) · [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) |
| Android APK | _вставити посилання на Google Drive_ |

## Про проєкт

Навчальний застосунок-«бібліотека компонентів» із мінімальним інтернет-магазином. Мета - показати розуміння архітектури віджетів, їхнього lifecycle, анімацій та базового state management **без сторонніх пакетів** (лише Flutter SDK).

Три вкладки:

1. **Віджети** - Showcase / component library: усі варіанти віджетів та інтерактивні контроли параметрів (стиль кнопки, loading, compact-режим, `maxValue`, тривалість анімації).
2. **Каталог** - список товарів із завантаженням через API-контракт (loading / error / data), фільтр «Лише обране», responsive-сітка.
3. **Профіль** - дані користувача, редагування з валідацією форми, обрані товари, лічильники з `AppState`.

Також: світла/темна теми (Material 3), бейдж кошика, `NavigationBar` ↔ `NavigationRail` залежно від ширини екрана.

## Реалізовані віджети

| Віджет | Тип | Що демонструє |
|---|---|---|
| [`CustomButton`](lib/widgets/custom_button.dart) | `StatelessWidget` | 4 стилі (`primary`, `secondary`, `danger`, `outline`), іконка, `isLoading`, вимкнений стан, кольори з `ColorScheme` |
| [`ProfileWidget`](lib/widgets/profile_widget.dart) | `StatelessWidget` | compact / expanded, `ThemeExtension` (`ProfileWidgetTheme`), responsive `LayoutBuilder` |
| [`AnimatedCounter`](lib/widgets/animated_counter.dart) | `StatefulWidget` + `TickerProviderStateMixin` | lifecycle (`initState`, `didUpdateWidget`, `dispose`), scale-анімація (`TweenSequence`), перехід кольору при досягненні максимуму, плавний progress (`TweenAnimationBuilder`), bounce кнопок |
| [`ProductCard`](lib/widgets/product_card.dart) | `StatefulWidget` | swipe для «обраного» (`Dismissible`), tap-анімації, zoom зображення (`InteractiveViewer`), shimmer під час завантаження |
| [`TapScale`](lib/widgets/tap_scale.dart) | `StatefulWidget` | перевикористовуваний bounce-ефект (`AnimatedScale`) |
| [`ShimmerBox`](lib/widgets/shimmer.dart) | `StatefulWidget` | skeleton-заглушка з градієнтом, що ковзає |

State management - власний `AppState extends ChangeNotifier` + `AppStateScope extends InheritedNotifier` ([`lib/utils/app_state.dart`](lib/utils/app_state.dart)). Принципи: single source of truth, імутабельні оновлення колекцій, розділення відповідальності (UI не змінює стан напряму), валідація й обробка помилок.

## Структура проєкту

```
lib/
├── main.dart                  # MyApp -> AppStateScope -> MaterialApp
├── screens/
│   ├── home_screen.dart       # навігація, AppBar, бейдж кошика
│   ├── showcase_screen.dart   # component library
│   ├── products_screen.dart   # каталог (loading/error/data)
│   └── profile_screen.dart
├── widgets/                   # custom віджети (див. таблицю вище)
├── models/                    # User, Product (immutable, copyWith, JSON)
├── services/product_api.dart  # API-контракт + MockProductApi
├── data/mock_data.dart        # демонстраційні дані
└── utils/                     # constants, themes, app_state, snackbars
test/
├── widgets/                   # widget-тести всіх custom віджетів
├── state/                     # тести AppState, моделей, MockProductApi
└── flows/                     # інтеграційні сценарії користувача
docs/                          # архітектура, діаграми, design system, API contract
```

## Вимоги

* Flutter **3.16.0** або новіший (Dart 3.2+)
* Android / iOS або Chrome (web demo)

## Запуск

У репозиторії зберігаються лише `lib/`, `test/`, `docs/` і конфігурація. Платформні папки (`android/`, `ios/`, `web/`) створює Flutter:

```bash
git clone https://github.com/<ваш-github-логін>/flutter-widgets-finichuk.git
cd flutter-widgets-finichuk

# одноразово: згенерувати платформні папки (наявні файли не перезаписуються)
flutter create . --platforms=web,android,ios --project-name mobile_widgets_app

flutter pub get
flutter run -d chrome        # або: flutter run  (емулятор/пристрій)
```

### Тести та покриття

```bash
flutter analyze
flutter test --coverage
# HTML-звіт (потрібен lcov):
genhtml coverage/lcov.info -o coverage/html
```

### Збірка

```bash
flutter build web --release --base-href "/flutter-widgets-finichuk/"
flutter build apk --release      # build/app/outputs/flutter-apk/app-release.apk
```

Деплой на GitHub Pages та збірка APK автоматизовані в [`.github/workflows/ci.yml`](.github/workflows/ci.yml) (докладніше - [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md)).

## Скріншоти головних екранів

| Віджети (showcase) | Каталог | Профіль |
|---|---|---|
| ![Showcase](docs/screenshots/showcase.png) | ![Каталог](docs/screenshots/products.png) | ![Профіль](docs/screenshots/profile.png) |

## Документація

* [Архітектура та діаграми](docs/ARCHITECTURE.md) - шари, дерево віджетів, потоки стану (Mermaid) + [`architecture.drawio`](docs/diagrams/architecture.drawio)
* [Design system](docs/DESIGN_SYSTEM.md) - кольори, типографіка, відступи, компоненти; токени - [`docs/design/tokens.json`](docs/design/tokens.json)
* [API contract](docs/API_CONTRACT.md)
* [Деплой](docs/DEPLOYMENT.md)

## Ліцензія

Навчальний проєкт (практична робота 5).
