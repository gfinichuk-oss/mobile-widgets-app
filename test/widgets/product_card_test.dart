import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/product_card.dart';
import 'package:mobile_widgets_app/widgets/shimmer.dart';

const _product = Product(
  id: 'p-1',
  title: 'Навушники',
  description: 'Бездротові, з шумозаглушенням',
  price: 2499,
  iconKey: 'headphones',
  colorValue: 0xFF3949AB,
  rating: 4.5,
);

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppThemes.light(),
    home: Scaffold(
      body: SingleChildScrollView(
        child: Center(child: SizedBox(width: 360, child: child)),
      ),
    ),
  );
}

const _favoriteButton = ValueKey<String>('favorite_button');
const _image = ValueKey<String>('product_image');

void main() {
  group('ProductCard Tests', () {
    testWidgets('renders product information', (tester) async {
      await tester.pumpWidget(
        _wrap(const ProductCard(product: _product, imageLoadDelay: Duration.zero)),
      );

      expect(find.text('Навушники'), findsOneWidget);
      expect(find.text('Бездротові, з шумозаглушенням'), findsOneWidget);
      expect(find.text('2499.00 грн'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
      expect(find.text('До кошика'), findsOneWidget);
    });

    testWidgets('add to cart button calls onAddToCart', (tester) async {
      var added = 0;
      await tester.pumpWidget(
        _wrap(
          ProductCard(
            product: _product,
            imageLoadDelay: Duration.zero,
            onAddToCart: () => added++,
          ),
        ),
      );

      await tester.tap(find.text('До кошика'));
      await tester.pumpAndSettle();

      expect(added, 1);
    });

    testWidgets('favorite button calls onFavoriteToggle', (tester) async {
      var toggles = 0;
      await tester.pumpWidget(
        _wrap(
          ProductCard(
            product: _product,
            imageLoadDelay: Duration.zero,
            onFavoriteToggle: () => toggles++,
          ),
        ),
      );

      await tester.tap(find.byKey(_favoriteButton));
      await tester.pumpAndSettle();

      expect(toggles, 1);
    });

    testWidgets('heart icon reflects isFavorite', (tester) async {
      await tester.pumpWidget(
        _wrap(const ProductCard(product: _product, imageLoadDelay: Duration.zero)),
      );
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsNothing);

      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            product: _product,
            isFavorite: true,
            imageLoadDelay: Duration.zero,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsNothing);
    });

    testWidgets('swipe toggles favorite and keeps the card in place',
        (tester) async {
      var toggles = 0;
      await tester.pumpWidget(
        _wrap(
          ProductCard(
            product: _product,
            imageLoadDelay: Duration.zero,
            onFavoriteToggle: () => toggles++,
          ),
        ),
      );

      await tester.fling(find.byType(Dismissible), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();

      expect(toggles, 1);
      expect(find.text('Навушники'), findsOneWidget, reason: 'картка не зникає');
    });

    testWidgets('shows shimmer while image is loading, then the image',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            product: _product,
            imageLoadDelay: Duration(milliseconds: 500),
          ),
        ),
      );

      expect(find.byType(ShimmerBox), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byType(ShimmerBox), findsNothing);
      expect(find.byIcon(Icons.headphones), findsOneWidget);
    });

    testWidgets('tapping the image opens zoom dialog and it can be closed',
        (tester) async {
      await tester.pumpWidget(
        _wrap(const ProductCard(product: _product, imageLoadDelay: Duration.zero)),
      );

      await tester.tap(find.byKey(_image));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.tap(find.byTooltip('Закрити'));
      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsNothing);
    });

    testWidgets('image is not tappable while loading', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const ProductCard(
            product: _product,
            imageLoadDelay: Duration(seconds: 1),
          ),
        ),
      );

      await tester.tap(find.byKey(_image));
      await tester.pump();

      expect(find.byType(InteractiveViewer), findsNothing);
    });
  });
}
