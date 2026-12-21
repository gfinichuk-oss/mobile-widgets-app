# Архітектура застосунку

Діаграми написано в Mermaid - GitHub відображає їх прямо в цьому файлі (це і є публічне посилання на документацію). Той самий матеріал у форматі draw.io: [`diagrams/architecture.drawio`](diagrams/architecture.drawio) (відкрити на <https://app.diagrams.net> → *File → Open from → Device*).

## 1. Шари застосунку

Залежності спрямовані лише вниз: UI не знає, звідки беруться дані; сервіс не знає про UI.

```mermaid
flowchart TD
    subgraph UI["UI layer"]
        Screens["screens/<br/>HomeScreen · ShowcaseScreen · ProductsScreen · ProfileScreen"]
        Widgets["widgets/<br/>CustomButton · ProfileWidget · AnimatedCounter · ProductCard · TapScale · ShimmerBox"]
    end
    subgraph State["State layer"]
        AppState["AppState (ChangeNotifier)<br/>favorites · cart · user · theme"]
        Scope["AppStateScope (InheritedNotifier)"]
    end
    subgraph Data["Data layer"]
        Api["ProductApi (interface)"]
        Mock["MockProductApi"]
        MockData["MockData (JSON)"]
    end
    Models["models/<br/>User · Product (immutable)"]
    Utils["utils/<br/>themes · constants"]

    Screens --> Widgets
    Screens --> Scope
    Scope --> AppState
    Screens --> Api
    Api -.implements.-> Mock
    Mock --> MockData
    AppState --> Models
    Widgets --> Models
    Widgets --> Utils
    Mock --> Models
```

## 2. Дерево віджетів (widget tree)

```mermaid
flowchart TD
    MyApp["MyApp (StatefulWidget)<br/>володіє AppState"]
    Scope["AppStateScope (InheritedNotifier)"]
    LB["ListenableBuilder"]
    MA["MaterialApp<br/>theme · darkTheme · themeMode"]
    Home["HomeScreen (StatefulWidget)<br/>Scaffold + AppBar + навігація"]
    Nav["NavigationBar / NavigationRail"]
    Stack["IndexedStack"]
    Show["ShowcaseScreen"]
    Prod["ProductsScreen"]
    Prof["ProfileScreen"]

    CB["CustomButton<br/>(Stateless)"]
    PW["ProfileWidget<br/>(Stateless)"]
    AC["AnimatedCounter<br/>(Stateful)"]
    PC["ProductCard<br/>(Stateful)"]
    TS["TapScale"]
    SB["ShimmerBox"]
    Dis["Dismissible"]
    IV["InteractiveViewer<br/>(zoom dialog)"]

    MyApp --> Scope --> LB --> MA --> Home
    Home --> Nav
    Home --> Stack
    Stack --> Show
    Stack --> Prod
    Stack --> Prof

    Show --> CB
    Show --> PW
    Show --> AC
    Show --> PC
    Prod --> PC
    Prod --> SB
    Prod --> CB
    Prof --> PW
    Prof --> CB

    AC --> TS
    PC --> Dis
    PC --> TS
    PC --> SB
    PC --> CB
    PC --> IV
    PW --> CB
```

Зв'язки «батько → дитина»: дані йдуть вниз через конструктори (`product`, `isFavorite`, `user`), події - вгору через колбеки (`onFavoriteToggle`, `onAddToCart`, `onEditPressed`).

## 3. Потоки стану (state flow)

### 3.1 Додавання в обране (`toggleFavorite`)

```mermaid
sequenceDiagram
    actor U as Користувач
    participant C as ProductCard
    participant S as ProductsScreen
    participant A as AppState
    participant H as HomeScreen / Profile

    U->>C: tap по сердечку або swipe
    C->>S: onFavoriteToggle()
    S->>A: toggleFavorite(product)
    A->>A: _validate(product)
    A->>A: створює НОВИЙ список (immutable update)
    A-->>S: notifyListeners() (через AppStateScope)
    A-->>H: notifyListeners()
    S->>C: rebuild з isFavorite = true
    C->>C: AnimatedSwitcher: серце «переключається»
    H->>H: ProfileScreen показує товар в «Обране»
```

### 3.2 Додавання в кошик (`addToCart`) з обробкою помилки

```mermaid
flowchart TD
    Tap["tap «До кошика»<br/>(TapScale bounce)"] --> Call["state.addToCart(product)"]
    Call --> Valid{"product.id<br/>не порожній?"}
    Valid -- ні --> Err1["ArgumentError"]
    Valid -- так --> Full{"кошик<br/>заповнений?<br/>(≥ 99)"}
    Full -- так --> Msg["errorMessage = «Кошик заповнений…»<br/>notifyListeners()<br/>return false"]
    Full -- ні --> Add["_cart = {..._cart, id: qty+1}<br/>errorMessage = null<br/>notifyListeners()<br/>return true"]
    Msg --> SnackErr["SnackBar з текстом помилки"]
    Add --> SnackOk["SnackBar «додано в кошик»<br/>+ бейдж у AppBar оновлюється"]
```

### 3.3 Завантаження каталогу (3 стани UI)

```mermaid
stateDiagram-v2
    [*] --> Loading: initState → api.fetchProducts()
    Loading --> Data: Future виконано
    Loading --> Error: ApiException
    Error --> Loading: «Спробувати ще раз»
    Data --> Data: фільтр «Лише обране»
    Loading: skeleton (ShimmerBox)
    Data: Wrap із ProductCard
    Error: повідомлення + retry
```

### 3.4 Lifecycle `AnimatedCounter`

```mermaid
stateDiagram-v2
    [*] --> initState: створення State
    initState: ініціалізація _value,<br/>AnimationController (scale + color)
    initState --> build
    build --> build: setState (+/−/reset)<br/>→ controller.forward з нуля
    build --> didUpdateWidget: батько змінив параметри
    didUpdateWidget: оновлює duration,<br/>обмежує значення maxValue
    didUpdateWidget --> build
    build --> dispose: віджет прибрано
    dispose: _controller.dispose()<br/>_colorController.dispose()
    dispose --> [*]
```

## 4. Принципи архітектури

| Принцип | Як реалізовано |
|---|---|
| Single source of truth | Обране, кошик, користувач і тема існують лише в `AppState`. `ProductCard` не зберігає «обране» сам, а отримує `isFavorite` від батька. |
| Immutable state updates | `_favoriteProducts` і `_cart` замінюються новими колекціями; геттери повертають `List.unmodifiable`. Моделі `User`/`Product` - `@immutable` + `copyWith`. |
| Separation of concerns | UI (`screens`, `widgets`) ↔ стан (`AppState`) ↔ дані (`ProductApi`). Екрани залежать від абстракції `ProductApi`, а не від `MockProductApi`. |
| Ephemeral vs app state | Стан демо-контролів (перемикачі в Showcase, фільтр) - локальний `setState`; глобальний - `AppState`. |
| Error handling & validation | `ArgumentError` для некоректних вхідних даних, `bool` + `errorMessage` для бізнес-обмежень, `ApiException` для мережевих помилок, `FormatException` для некоректного JSON, валідатори форм. |
| Lifecycle | `AnimatedCounter`/`ProductCard`/`ShimmerBox` коректно створюють і звільняють `AnimationController`/`Timer` (`dispose`). |

## 5. Чому без сторонніх пакетів

Завдання оцінює розуміння віджетів і state management. `ChangeNotifier` + `InheritedNotifier` - це те, на чому побудовані `provider` та `Riverpod`; їх реалізація «вручну» показує механізм, а не обгортку. Міграція на `provider` потребує лише заміни `AppStateScope` на `ChangeNotifierProvider`.
