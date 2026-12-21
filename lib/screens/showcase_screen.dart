import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../utils/snackbars.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_card.dart';
import '../widgets/profile_widget.dart';

/// Showcase / Component Library: усі custom віджети з усіма варіантами
/// та інтерактивними контролами для зміни їхніх параметрів.
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  // Локальний (ephemeral) стан демо-контролів - він потрібен лише цьому
  // екрану, тому живе в State, а не в AppState.
  CustomButtonStyle _style = CustomButtonStyle.primary;
  bool _isLoading = false;
  bool _showIcon = true;
  bool _enabled = true;
  bool _compactProfile = false;
  double _maxValue = 20;
  double _durationMs = 300;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser ?? MockData.currentUser;
    final sample = MockData.products.first;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          children: <Widget>[
            // ---------------------------------------------- CustomButton
            // Приклад:
            //   CustomButton(text: 'Зберегти', style: CustomButtonStyle.primary,
            //                icon: Icon(Icons.save), onPressed: save)
            _Section(
              title: 'CustomButton',
              subtitle: 'StatelessWidget · 4 стилі · іконка · loading',
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final style in CustomButtonStyle.values)
                      ChoiceChip(
                        label: Text(style.name),
                        selected: _style == style,
                        onSelected: (_) => setState(() => _style = style),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('isLoading'),
                  value: _isLoading,
                  onChanged: (value) => setState(() => _isLoading = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('icon'),
                  value: _showIcon,
                  onChanged: (value) => setState(() => _showIcon = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('enabled (onPressed != null)'),
                  value: _enabled,
                  onChanged: (value) => setState(() => _enabled = value),
                ),
                const SizedBox(height: AppConstants.spacingS),
                CustomButton(
                  text: 'Інтерактивний приклад',
                  style: _style,
                  isLoading: _isLoading,
                  icon: _showIcon ? const Icon(Icons.rocket_launch_outlined) : null,
                  onPressed: _enabled
                      ? () => showAppSnackBar(context, 'Натиснуто: ${_style.name}')
                      : null,
                ),
                const Divider(height: AppConstants.spacingL * 2),
                Text('Усі варіанти', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: AppConstants.spacingS),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    for (final style in CustomButtonStyle.values)
                      CustomButton(
                        text: style.name,
                        style: style,
                        onPressed: () {},
                      ),
                  ],
                ),
              ],
            ),

            // ------------------------------------------- ProfileWidget
            // Приклад:
            //   ProfileWidget(user: user, isCompact: true,
            //                 onEditPressed: () => edit(user))
            _Section(
              title: 'ProfileWidget',
              subtitle: 'StatelessWidget · compact/expanded · Theme · responsive',
              children: <Widget>[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('isCompact'),
                  value: _compactProfile,
                  onChanged: (value) => setState(() => _compactProfile = value),
                ),
                ProfileWidget(
                  user: user,
                  isCompact: _compactProfile,
                  onEditPressed: () => showAppSnackBar(context, 'Редагування профілю'),
                ),
              ],
            ),

            // ----------------------------------------- AnimatedCounter
            // Приклад:
            //   AnimatedCounter(maxValue: 10,
            //                   animationDuration: Duration(milliseconds: 400))
            _Section(
              title: 'AnimatedCounter',
              subtitle: 'StatefulWidget · scale · color · bounce · progress',
              children: <Widget>[
                Text('maxValue: ${_maxValue.round()}'),
                Slider(
                  value: _maxValue,
                  min: 5,
                  max: 50,
                  divisions: 9,
                  label: _maxValue.round().toString(),
                  onChanged: (value) => setState(() => _maxValue = value),
                ),
                Text('animationDuration: ${_durationMs.round()} мс'),
                Slider(
                  value: _durationMs,
                  min: 100,
                  max: 1000,
                  divisions: 9,
                  label: '${_durationMs.round()} мс',
                  onChanged: (value) => setState(() => _durationMs = value),
                ),
                const SizedBox(height: AppConstants.spacingS),
                Center(
                  child: AnimatedCounter(
                    maxValue: _maxValue.round(),
                    animationDuration: Duration(milliseconds: _durationMs.round()),
                  ),
                ),
              ],
            ),

            // ---------------------------------------------- ProductCard
            // Приклад:
            //   ProductCard(product: p, isFavorite: fav,
            //               onFavoriteToggle: toggle, onAddToCart: add)
            _Section(
              title: 'ProductCard',
              subtitle: 'StatefulWidget · swipe · tap · zoom · shimmer',
              children: <Widget>[
                const Text('Свайпніть картку, торкніться зображення або сердечка.'),
                const SizedBox(height: AppConstants.spacingS),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: ProductCard(
                      product: sample,
                      isFavorite: state.isFavorite(sample),
                      onFavoriteToggle: () => state.toggleFavorite(sample),
                      onAddToCart: () {
                        final added = state.addToCart(sample);
                        showAppSnackBar(
                          context,
                          added
                              ? '"${sample.title}" додано в кошик'
                              : state.errorMessage ?? 'Помилка',
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingM),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: textTheme.titleLarge),
            Text(subtitle, style: textTheme.bodySmall),
            const SizedBox(height: AppConstants.spacingM),
            ...children,
          ],
        ),
      ),
    );
  }
}
