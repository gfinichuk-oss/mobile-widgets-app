import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'screens/home_screen.dart';
import 'services/product_api.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/themes.dart';

void main() => runApp(const MyApp());

/// Корінь застосунку: MyApp -> AppStateScope -> MaterialApp -> HomeScreen.
class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.appState,
    this.productApi = const MockProductApi(),
  });

  /// Дозволяє підставити готовий стан (наприклад, у тестах).
  final AppState? appState;
  final ProductApi productApi;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppState _state;

  /// Стан, створений тут, звільняємо в dispose; переданий ззовні - ні.
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState(currentUser: MockData.currentUser);
  }

  @override
  void dispose() {
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppThemes.light(),
            darkTheme: AppThemes.dark(),
            themeMode: _state.themeMode,
            home: HomeScreen(productApi: widget.productApi),
          );
        },
      ),
    );
  }
}
