import 'package:flutter/material.dart';

import '../services/product_api.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import 'products_screen.dart';
import 'profile_screen.dart';
import 'showcase_screen.dart';

/// Головний екран (MainScreen з діаграми архітектури): навігація між
/// трьома вкладками + AppBar із перемикачем теми та бейджем кошика.
///
/// Responsive: на екранах < 900 px - нижня NavigationBar, на ширших -
/// бічна NavigationRail.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.productApi = const MockProductApi()});

  final ProductApi productApi;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_Destination> _destinations = <_Destination>[
    _Destination('Віджети', Icons.widgets_outlined, Icons.widgets),
    _Destination('Каталог', Icons.storefront_outlined, Icons.storefront),
    _Destination('Профіль', Icons.person_outline, Icons.person),
  ];

  static const List<String> _navKeys = <String>[
    'nav_showcase',
    'nav_products',
    'nav_profile',
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final body = IndexedStack(
      index: _index,
      children: <Widget>[
        const ShowcaseScreen(),
        ProductsScreen(api: widget.productApi),
        const ProfileScreen(),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= AppConstants.desktopBreakpoint;

        return Scaffold(
          appBar: AppBar(
            title: Text(_destinations[_index].label),
            actions: <Widget>[
              IconButton(
                key: const ValueKey<String>('theme_toggle'),
                tooltip: 'Змінити тему',
                icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
                onPressed: state.toggleTheme,
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppConstants.spacingM),
                child: Badge(
                  key: const ValueKey<String>('cart_badge'),
                  isLabelVisible: state.cartItemsCount > 0,
                  label: Text('${state.cartItemsCount}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ],
          ),
          body: useRail
              ? Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: _index,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) => setState(() => _index = i),
                      destinations: <NavigationRailDestination>[
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.selectedIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                )
              : body,
          bottomNavigationBar: useRail
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: <Widget>[
                    for (var i = 0; i < _destinations.length; i++)
                      NavigationDestination(
                        key: ValueKey<String>(_navKeys[i]),
                        icon: Icon(_destinations[i].icon),
                        selectedIcon: Icon(_destinations[i].selectedIcon),
                        label: _destinations[i].label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
