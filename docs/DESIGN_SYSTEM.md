# Design system

Material 3, згенеровано з одного seed-кольору (`ColorScheme.fromSeed`) - світла й темна теми узгоджені автоматично. Токени також у машинозчитуваному вигляді: [`design/tokens.json`](design/tokens.json) (імпортується в Figma через плагін *Tokens Studio* / *Variables Import*).

## Кольори

| Токен | Значення | Використання |
|---|---|---|
| `seed` | `#3F51B5` | джерело `ColorScheme` (Indigo) |
| `primary` / `onPrimary` | з `fromSeed` | основні кнопки, ціни, акценти |
| `secondaryContainer` / `onSecondaryContainer` | з `fromSeed` | `secondary`-кнопка, фон `ProfileWidget` |
| `error` / `onError` | з `fromSeed` | `danger`-кнопка, активне серце |
| `errorContainer` | з `fromSeed` | підкладка під час свайпу картки |
| `success` | `#2E7D32` | колір лічильника при досягненні максимуму |

Правило: віджети **не** містять жорстко заданих кольорів інтерфейсу - лише `Theme.of(context).colorScheme.*`. Винятки: колір «зображення» товару (дані моделі) та `Colors.white` на аватарі/зображенні.

## Типографіка

Використовується стандартна шкала Material 3 (`Theme.of(context).textTheme`):

| Стиль | Де |
|---|---|
| `displayMedium` (bold) | число в `AnimatedCounter` |
| `headlineMedium` | числа у статистиці профілю |
| `titleLarge` | заголовки секцій Showcase, ім'я у `ProfileWidget` |
| `titleMedium` | назва та ціна товару, ім'я у compact-режимі |
| `bodyMedium` / `bodySmall` | описи, email, підписи |
| `labelLarge` | підзаголовки груп |

## Відступи та радіуси

| Токен | px | Константа |
|---|---|---|
| spacing-S | 8 | `AppConstants.spacingS` |
| spacing-M | 16 | `AppConstants.spacingM` |
| spacing-L | 24 | `AppConstants.spacingL` |
| radius-M | 12 | `AppConstants.radiusM` (кнопки, картки, skeleton) |
| radius-L | 20 | `AppConstants.radiusL` (`ProfileWidget`, zoom) |

Breakpoints: **600 px** (tablet: розгорнутий профіль у рядок, 2 колонки каталогу), **900 px** (desktop: `NavigationRail`, 3 колонки).

## Рух (motion)

| Анімація | Тривалість | Крива |
|---|---|---|
| Scale числа лічильника | `animationDuration` (за замовч. 300 мс) | easeOut → easeIn |
| Перехід кольору лічильника | `animationDuration` | linear (lerp) |
| Progress-індикатор | `animationDuration` | easeInOut |
| Bounce кнопок (`TapScale`) | 90 мс вниз / 450 мс назад | easeOut / elasticOut |
| Swap серця | 200 мс | scale |
| Zoom-діалог | 250 мс | easeOutBack + fade |
| Shimmer | 1400 мс, loop | linear |

## Компоненти

### CustomButton

| Варіант | Фон | Текст/іконка | Рамка |
|---|---|---|---|
| `primary` | `primary` | `onPrimary` | - |
| `secondary` | `secondaryContainer` | `onSecondaryContainer` | - |
| `danger` | `error` | `onError` | - |
| `outline` | прозорий | `primary` | `primary` |

Стани: default · loading (спінер замість іконки, натискання блокуються) · disabled (`onPressed == null`, opacity 50 %). Мінімальний розмір 64×48.

### ProfileWidget

| Режим | Вміст |
|---|---|
| compact | аватар (r=22) · ім'я · email · іконка «редагувати» |
| expanded, < 600 px | колонка: аватар (r=44) · ім'я · email · роль (Chip) · кнопка «Редагувати» |
| expanded, ≥ 600 px | рядок: аватар · дані · кнопка |

Налаштовується через `ThemeExtension` `ProfileWidgetTheme`: `backgroundColor`, `borderRadius`, `avatarRadius`, `compactAvatarRadius`.

### AnimatedCounter

Число (scale-пульсація) · підпис `n / max` · progress-бар · кнопки `−`, reset, `+` (bounce). Колір: `primaryColor` → `success` при `value == maxValue`.

### ProductCard

«Зображення» 4:3 (градієнт кольору товару + іконка; shimmer під час завантаження) · кнопка-сердечко поверх зображення · назва · опис (до 2 рядків) · ціна + рейтинг · кнопка «До кошика». Жести: swipe ←/→ = обране, tap по зображенню = zoom.

## Доступність

* Підказки (`tooltip`) на всіх іконкових кнопках.
* Контраст кольорів гарантується парами `X` / `onX` з Material 3.
* Мінімальна цільова область натискання кнопок - 48 px.
