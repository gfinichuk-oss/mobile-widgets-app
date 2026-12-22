# Чек-лист подання роботи

Подання: **GitHub repository + Live demo URL + Video demonstration + Design documentation + Architecture diagrams**.

## Перед здачею: перевірка на своєму комп'ютері

```bash
flutter --version                       # має бути 3.16.0 або новіше
flutter create . --platforms=web,android,ios --project-name mobile_widgets_app
flutter pub get
flutter analyze
flutter test --coverage
flutter run -d chrome                   # пройти всі вкладки вручну
```

Усі тести мають бути зеленими, а `flutter analyze` - без errors.

## DEL-1. GitHub Repository

1. На github.com створити **публічний** репозиторій `flutter-widgets-finichuk` (без README/.gitignore - вони вже є в проєкті).
2. Налаштувати автора комітів (ім'я та email з вашого GitHub) і переписати його в історії:
   ```bash
   git config user.name "Ваше Ім'я"
   git config user.email "ваш-email@example.com"
   git rebase -r --root --exec "git commit --amend --no-edit --reset-author"
   ```
3. Підключити репозиторій і відправити код:
   ```bash
   git remote add origin https://github.com/<логін>/flutter-widgets-finichuk.git
   git push -u origin main
   ```
4. Перевірити: `git log --oneline` показує ≥ 10 комітів; README відображається.

**Evidence:** посилання на репозиторій.

## DEL-2. Live Application

1. *Settings → Pages → Source → GitHub Actions*.
2. Після push перейти у вкладку *Actions* і дочекатися зеленого запуску `CI and deploy`.
3. Адреса: `https://<логін>.github.io/flutter-widgets-finichuk/`.
4. Відкрити на телефоні та ПК - перевірити responsive (на ширині ≥ 900 px з'являється бічна навігація).

**Evidence:** Live demo URL. Додатково: APK з *Actions → Artifacts → app-release-apk* → Google Drive; HTML-звіт покриття - artifact `coverage-report`.

## DEL-3. Design System Documentation

* Текст і таблиці: [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md), токени: [`design/tokens.json`](design/tokens.json).
* Figma-файл уже створено: https://www.figma.com/design/eeBocKmyLqYkLtZxCfR5fS (сторінки *Foundations* і *Components*). Залишилось тільки відкрити доступ: *Share → Anyone with the link can view*.
* (Запасний варіант, якщо файл потрібно зробити заново) Figma: створити файл → імпортувати токени (плагін *Tokens Studio for Figma* → *Load from JSON*) → побудувати сторінки *Colors*, *Typography*, *Components* (CustomButton × 4 стилі × 3 стани, ProfileWidget compact/expanded, AnimatedCounter, ProductCard) → *Share → Anyone with the link can view*.

**Evidence:** публічне посилання на Figma/Sketch.

## DEL-4. Video Demonstration (2-3 хв)

Запис екрана (Win+G / Cmd+Shift+5 / OBS) → YouTube або Vimeo, доступ «за посиланням».

| Час | Що показати і казати |
|---|---|
| 0:00-0:15 | Назва роботи, автор, що було зроблено; відкрити live demo |
| 0:15-0:55 | Вкладка «Віджети»: перемикати стилі `CustomButton`, `isLoading`, `isCompact`; рухати слайдери `maxValue` і тривалості |
| 0:55-1:30 | `AnimatedCounter`: scale при кліку, колір при досягненні максимуму, progress, bounce кнопок; пояснити `TickerProviderStateMixin` і `dispose` |
| 1:30-2:10 | «Каталог»: shimmer під час завантаження, swipe для «обраного», zoom зображення, «До кошика» → бейдж; фільтр «Лише обране» |
| 2:10-2:30 | «Профіль»: редагування з валідацією; перемикання теми; змінити ширину вікна - responsive |
| 2:30-2:50 | Відкрити DevTools → *Performance* (overlay) - показати 60 FPS; коротко показати `AppState` і діаграму архітектури |

**Evidence:** публічне посилання YouTube/Vimeo.

## DEL-5. Architecture Documentation

* [`ARCHITECTURE.md`](ARCHITECTURE.md) - Mermaid-діаграми (шари, widget tree, state flows, lifecycle) - GitHub показує їх одразу. Посилання вигляду `https://github.com/<логін>/flutter-widgets-finichuk/blob/main/docs/ARCHITECTURE.md`.
* [`diagrams/architecture.drawio`](diagrams/architecture.drawio) - draw.io з 3 сторінками (відкрити на app.diagrams.net → *File → Open from → Device*; за потреби *File → Share* / експорт PNG).
* [`API_CONTRACT.md`](API_CONTRACT.md) - API contract.

**Evidence:** публічні посилання на документацію.

## Що підготувати до захисту

Будьте готові пояснити своїми словами: чим `StatelessWidget` відрізняється від `StatefulWidget`; що відбувається в `initState`/`didUpdateWidget`/`dispose` у `AnimatedCounter` і навіщо `TickerProviderStateMixin`; як `AppStateScope` (`InheritedNotifier`) перебудовує віджети; чому `isFavorite` передається в `ProductCard` зверху, а не зберігається в самій картці; як працює `Dismissible` з `confirmDismiss: false`.
