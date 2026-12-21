import 'dart:async';

import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/constants.dart';
import 'custom_button.dart';
import 'shimmer.dart';
import 'tap_scale.dart';

/// Інтерактивна картка товару (StatefulWidget).
///
/// Інтерактивні елементи:
///  * **Swipe** вправо/вліво - додати/прибрати з обраного (Dismissible);
///  * **Tap animation** - кнопки пружно стискаються ([TapScale]);
///  * **Image zoom** - tap по зображенню відкриває збільшений перегляд
///    із pinch-to-zoom (InteractiveViewer);
///  * **Shimmer** - поки "зображення" завантажується.
///
/// Стан "обране" належить батькові ([isFavorite]) - картка лише повідомляє
/// про подію через [onFavoriteToggle] (single source of truth).
///
/// Приклад:
/// ```dart
/// ProductCard(
///   product: product,
///   isFavorite: state.isFavorite(product),
///   onFavoriteToggle: () => state.toggleFavorite(product),
///   onAddToCart: () => state.addToCart(product),
/// )
/// ```
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onFavoriteToggle,
    this.onAddToCart,
    this.isFavorite = false,
    this.imageLoadDelay = AppConstants.imageLoadDelay,
  });

  final Product product;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;
  final bool isFavorite;

  /// Тривалість імітації завантаження зображення (Duration.zero - без shimmer).
  final Duration imageLoadDelay;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  Timer? _loadTimer;
  late bool _isLoading;

  @override
  void initState() {
    super.initState();
    _isLoading = widget.imageLoadDelay > Duration.zero;
    if (_isLoading) {
      _loadTimer = Timer(widget.imageLoadDelay, () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  Future<void> _openZoom() {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Закрити',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, _, __) => _ZoomDialog(product: widget.product),
      transitionBuilder: (context, animation, _, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = widget.product;
    final isFavorite = widget.isFavorite;

    final card = Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              GestureDetector(
                key: const ValueKey<String>('product_image'),
                onTap: _isLoading ? null : _openZoom,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: AnimatedSwitcher(
                    duration: AppConstants.shortAnimation,
                    child: _isLoading
                        ? const ShimmerBox(
                            key: ValueKey<String>('shimmer'),
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: BorderRadius.zero,
                          )
                        : _ProductImage(
                            key: const ValueKey<String>('image'),
                            product: product,
                          ),
                  ),
                ),
              ),
              Positioned(
                top: AppConstants.spacingS,
                right: AppConstants.spacingS,
                child: TapScale(
                  child: IconButton.filledTonal(
                    key: const ValueKey<String>('favorite_button'),
                    tooltip: isFavorite
                        ? 'Прибрати з обраного'
                        : 'Додати в обране',
                    onPressed: widget.onFavoriteToggle,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey<bool>(isFavorite),
                        color: isFavorite ? scheme.error : null,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  product.title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  product.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppConstants.spacingS),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        product.formattedPrice,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: scheme.primary),
                      ),
                    ),
                    const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingS + 4),
                TapScale(
                  child: SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'До кошика',
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: widget.onAddToCart,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // confirmDismiss повертає false: картка не зникає зі списку,
    // а свайп працює як "перемикач" обраного.
    return Dismissible(
      key: ValueKey<String>('dismiss_${product.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        widget.onFavoriteToggle?.call();
        return false;
      },
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        isFavorite: isFavorite,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        isFavorite: isFavorite,
      ),
      child: card,
    );
  }
}

/// "Зображення" товару: градієнт кольору товару + іконка.
class _ProductImage extends StatelessWidget {
  const _ProductImage({super.key, required this.product, this.iconSize = 64});

  final Product product;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final base = Color(product.colorValue);
    final light = Color.lerp(base, Colors.white, 0.35) ?? base;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[light, base],
        ),
      ),
      child: Center(
        child: Icon(
          AppIcons.resolve(product.iconKey),
          size: iconSize,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Підкладка, яку видно під час свайпу картки.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.alignment, required this.isFavorite});

  final Alignment alignment;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Icon(
        isFavorite ? Icons.heart_broken_outlined : Icons.favorite,
        color: scheme.onErrorContainer,
        size: 32,
      ),
    );
  }
}

/// Повноекранний перегляд із pinch-to-zoom.
class _ZoomDialog extends StatelessWidget {
  const _ZoomDialog({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          children: <Widget>[
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingL),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusL),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: AspectRatio(
                      aspectRatio: 4 / 3,
                      child: _ProductImage(product: product, iconSize: 120),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: AppConstants.spacingS,
              right: AppConstants.spacingS,
              child: IconButton.filledTonal(
                tooltip: 'Закрити',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
