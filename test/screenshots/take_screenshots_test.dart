import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/data/mock_data.dart';
import 'package:mobile_widgets_app/main.dart';
import 'package:mobile_widgets_app/services/product_api.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';

/// Генерує docs/screenshots/*.png зі справжнім рендерингом застосунку.
///
/// Запуск: SCREENSHOTS=1 flutter test --update-goldens test/screenshots
/// Звичайний `flutter test` ці тести пропускає.
Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final loader = FontLoader(family);
  for (final f in files) {
    final file = File('$root/bin/cache/artifacts/material_fonts/$f');
    if (file.existsSync()) {
      loader.addFont(Future<ByteData>.value(
          ByteData.view(file.readAsBytesSync().buffer)));
    }
  }
  await loader.load();
}

/// Без SCREENSHOTS=1 тести пропускаються, щоб звичайний `flutter test` не чіпав docs/.
final bool _enabled = Platform.environment['SCREENSHOTS'] == '1';

void main() {
  setUpAll(() async {
    await _loadFont('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    String? tabKey,
    Future<void> Function()? prepare,
  }) async {
    tester.view.physicalSize = const Size(780, 1688); // 390x844 @2x
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState(currentUser: MockData.currentUser);
    addTearDown(state.dispose);
    await tester.pumpWidget(MyApp(
      appState: state,
      productApi: const MockProductApi(latency: Duration.zero),
    ));
    await tester.pumpAndSettle();
    if (tabKey != null) {
      await tester.tap(find.byKey(ValueKey<String>(tabKey)));
      await tester.pumpAndSettle();
    }
    if (prepare != null) {
      await prepare();
      await tester.pumpAndSettle();
    }
    await expectLater(
      find.byType(MyApp),
      matchesGoldenFile('../../docs/screenshots/$name.png'),
    );
  }

  testWidgets('showcase', (tester) => shoot(tester, 'showcase'), skip: !_enabled);

  testWidgets('products', (tester) => shoot(tester, 'products', tabKey: 'nav_products'), skip: !_enabled);

  testWidgets('profile', (tester) async {
    await shoot(
      tester,
      'profile',
      tabKey: 'nav_products',
      prepare: () async {
        final favs = find.byKey(const ValueKey<String>('favorite_button'));
        for (var i = 0; i < 2 && i < favs.evaluate().length; i++) {
          await tester.tap(favs.at(i));
          await tester.pump();
        }
        await tester.tap(find.byKey(const ValueKey<String>('nav_profile')));
      },
    );
  }, skip: !_enabled);
}
