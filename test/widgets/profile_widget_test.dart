import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/profile_widget.dart';

const _user = User(
  id: 'u1',
  name: 'Іван Петренко',
  email: 'ivan@example.com',
  role: 'Студент',
);

Widget _wrap(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppThemes.light(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _setScreenWidth(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  group('ProfileWidget Tests', () {
    testWidgets('shows avatar initials, name and email', (tester) async {
      await tester.pumpWidget(_wrap(const ProfileWidget(user: _user)));

      expect(find.text('ІП'), findsOneWidget);
      expect(find.text('Іван Петренко'), findsOneWidget);
      expect(find.text('ivan@example.com'), findsOneWidget);
    });

    testWidgets('expanded mode shows role and edit button', (tester) async {
      var edits = 0;
      await tester.pumpWidget(
        _wrap(ProfileWidget(user: _user, onEditPressed: () => edits++)),
      );

      expect(find.text('Студент'), findsOneWidget);
      await tester.tap(find.text('Редагувати'));
      await tester.pump();

      expect(edits, 1);
    });

    testWidgets('compact mode hides role and uses icon edit button',
        (tester) async {
      var edits = 0;
      await tester.pumpWidget(
        _wrap(
          ProfileWidget(user: _user, isCompact: true, onEditPressed: () => edits++),
        ),
      );

      expect(find.text('Студент'), findsNothing);
      expect(find.text('Редагувати'), findsNothing);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pump();

      expect(edits, 1);
    });

    testWidgets('no edit controls without onEditPressed', (tester) async {
      await tester.pumpWidget(_wrap(const ProfileWidget(user: _user)));

      expect(find.text('Редагувати'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });

    testWidgets('uses wide layout on large screens', (tester) async {
      _setScreenWidth(tester, 1000);
      await tester.pumpWidget(
        _wrap(ProfileWidget(user: _user, onEditPressed: () {})),
      );

      expect(find.byKey(const ValueKey<String>('profile_wide_layout')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('profile_narrow_layout')), findsNothing);
    });

    testWidgets('uses narrow layout on small screens', (tester) async {
      _setScreenWidth(tester, 400);
      await tester.pumpWidget(
        _wrap(ProfileWidget(user: _user, onEditPressed: () {})),
      );

      expect(find.byKey(const ValueKey<String>('profile_narrow_layout')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('profile_wide_layout')), findsNothing);
    });

    testWidgets('is customizable through ProfileWidgetTheme', (tester) async {
      const customColor = Color(0xFFFFE0B2);
      final theme = AppThemes.light().copyWith(
        extensions: const <ThemeExtension<dynamic>>[
          ProfileWidgetTheme(
            backgroundColor: customColor,
            borderRadius: 4,
            avatarRadius: 30,
            compactAvatarRadius: 15,
          ),
        ],
      );
      await tester.pumpWidget(_wrap(const ProfileWidget(user: _user), theme: theme));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ProfileWidget),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, customColor);
    });

    test('User.initials handles edge cases', () {
      expect(const User(id: '1', name: 'Марія', email: 'm@x.ua').initials, 'М');
      expect(const User(id: '1', name: '   ', email: 'm@x.ua').initials, '?');
      expect(
        const User(id: '1', name: 'іван  петрович  коваль', email: 'm@x.ua').initials,
        'ІП',
      );
    });
  });
}
