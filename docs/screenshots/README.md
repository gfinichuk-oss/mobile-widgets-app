# Скріншоти

Додайте сюди три PNG (їх використовує головний README):

| Файл | Що знімати |
|---|---|
| `showcase.png` | вкладка «Віджети» (кнопки, профіль, лічильник) |
| `products.png` | вкладка «Каталог» із завантаженими картками |
| `profile.png` | вкладка «Профіль» з кількома обраними товарами |

Як зробити: `flutter run -d chrome`, DevTools браузера → режим пристрою (Ctrl+Shift+M) → 390×844 → «Capture screenshot». Або кнопка скріншота в Android Studio / Xcode Simulator (Cmd+S).


## Автоматично (рекомендовано)

Після пушу в GitHub відкрийте Actions → останній запуск → артефакт **screenshots**. Розпакуйте три PNG у цю папку, закомітьте й запуште.
Локально те саме: `SCREENSHOTS=1 flutter test --update-goldens test/screenshots` (у PowerShell: `$env:SCREENSHOTS=1; flutter test --update-goldens test/screenshots`).
Знімки малюються тестовим рушієм із шрифтами Roboto та MaterialIcons із Flutter SDK, тож можуть трохи відрізнятися від браузера.

В артефакті також є `screenshots.pdf` (три знімки на сторінках A4) для подання. Локально: `pip install img2pdf`, потім
`img2pdf showcase.png products.png profile.png --pagesize A4 --fit into -o screenshots.pdf`.
