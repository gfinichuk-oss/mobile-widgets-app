import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_api.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../utils/snackbars.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer.dart';

/// Каталог товарів: завантаження через [ProductApi] з трьома станами UI
/// (loading / error / data) та фільтром "Лише обране".
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key, this.api = const MockProductApi()});

  final ProductApi api;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> _future;
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  /// Запускає завантаження; помилка відображається через [FutureBuilder],
  /// тому `ignore()` лише позначає її як оброблену для zone (без "unhandled").
  Future<List<Product>> _load() {
    final future = widget.api.fetchProducts();
    future.ignore();
    return future;
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  /// Кількість колонок залежно від ширини (responsive).
  static double _cardWidth(double maxWidth) {
    const spacing = AppConstants.spacingM;
    final columns = maxWidth >= AppConstants.desktopBreakpoint
        ? 3
        : maxWidth >= AppConstants.tabletBreakpoint
            ? 2
            : 1;
    return (maxWidth - spacing * 2 - spacing * (columns - 1)) / columns;
  }

  void _addToCart(AppState state, Product product) {
    final added = state.addToCart(product);
    showAppSnackBar(
      context,
      added
          ? '"${product.title}" додано в кошик'
          : state.errorMessage ?? 'Не вдалося додати товар',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingS,
          ),
          child: Row(
            children: <Widget>[
              FilterChip(
                key: const ValueKey<String>('only_favorites_chip'),
                avatar: const Icon(Icons.favorite, size: 18),
                label: const Text('Лише обране'),
                selected: _onlyFavorites,
                onSelected: (value) => setState(() => _onlyFavorites = value),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Product>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const _ProductsSkeleton();
              }
              if (snapshot.hasError) {
                final error = snapshot.error;
                return _ErrorView(
                  message: error is ApiException
                      ? error.message
                      : 'Сталася невідома помилка',
                  onRetry: _reload,
                );
              }

              var products = snapshot.data ?? const <Product>[];
              if (_onlyFavorites) {
                products = products.where(state.isFavorite).toList();
              }
              if (products.isEmpty) {
                return Center(
                  child: Text(
                    _onlyFavorites
                        ? 'У вас ще немає обраних товарів'
                        : 'Товарів не знайдено',
                  ),
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = _cardWidth(constraints.maxWidth);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingM,
                      0,
                      AppConstants.spacingM,
                      AppConstants.spacingM,
                    ),
                    child: Wrap(
                      spacing: AppConstants.spacingM,
                      runSpacing: AppConstants.spacingM,
                      children: <Widget>[
                        for (final product in products)
                          SizedBox(
                            width: width,
                            child: ProductCard(
                              key: ValueKey<String>('card_${product.id}'),
                              product: product,
                              isFavorite: state.isFavorite(product),
                              onFavoriteToggle: () => state.toggleFavorite(product),
                              onAddToCart: () => _addToCart(state, product),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Skeleton-екран на час завантаження списку.
class _ProductsSkeleton extends StatelessWidget {
  const _ProductsSkeleton();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = _ProductsScreenState._cardWidth(constraints.maxWidth);
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
          child: Wrap(
            spacing: AppConstants.spacingM,
            runSpacing: AppConstants.spacingM,
            children: <Widget>[
              for (var i = 0; i < 4; i++)
                ShimmerBox(
                  key: ValueKey<String>('skeleton_$i'),
                  width: width,
                  height: 280,
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppConstants.spacingM),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppConstants.spacingM),
            CustomButton(
              key: const ValueKey<String>('retry_button'),
              text: 'Спробувати ще раз',
              icon: const Icon(Icons.refresh),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
