# Деплой та збірка

## Flutter Web → GitHub Pages (автоматично)

Workflow [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) при кожному push у `main`:

1. `flutter create .` - генерує `web/`, `android/`, `ios/` (наявні файли не чіпає);
2. `flutter analyze` та `flutter test --coverage`;
3. будує web з `--base-href "/<назва-репозиторію>/"`;
4. публікує на GitHub Pages.

**Одноразове налаштування:** *Settings → Pages → Build and deployment → Source: **GitHub Actions***.

Після першого успішного запуску адреса: `https://<логін>.github.io/flutter-widgets-finichuk/` - це і є **Live demo URL**.

## Flutter Web → Firebase Hosting (альтернатива)

```bash
flutter build web --release
npm install -g firebase-tools
firebase login
firebase init hosting        # public directory: build/web, single-page app: yes
firebase deploy --only hosting
```

## Android APK

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

CI теж збирає APK: *Actions → останній запуск → Artifacts → app-release-apk*. Завантажте файл на Google Drive та відкрийте доступ «усі, хто має посилання» - це **Download link для APK**.

## iOS Simulator (якщо є Mac)

```bash
open -a Simulator
flutter run -d "iPhone 15"
```

Запис екрана: `xcrun simctl io booted recordVideo demo-ios.mov` (зупинка - Ctrl+C).

## Test coverage report

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html    # brew install lcov / apt install lcov
open coverage/html/index.html
```

У CI HTML-звіт доступний як artifact `coverage-report`.
