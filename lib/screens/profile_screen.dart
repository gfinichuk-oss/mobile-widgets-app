import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/user.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';

/// Профіль користувача: дані, статистика з AppState та обрані товари.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _edit(BuildContext context, AppState state, User user) async {
    final updated = await showDialog<User>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
    if (updated != null) {
      state.updateUser(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final user = state.currentUser;
    final textTheme = Theme.of(context).textTheme;

    if (user == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.person_off_outlined, size: 56),
            const SizedBox(height: AppConstants.spacingM),
            const Text('Ви не увійшли в обліковий запис'),
            const SizedBox(height: AppConstants.spacingM),
            CustomButton(
              key: const ValueKey<String>('sign_in_button'),
              text: 'Увійти як демо-користувач',
              icon: const Icon(Icons.login),
              onPressed: () => state.signIn(MockData.currentUser),
            ),
          ],
        ),
      );
    }

    final favorites = state.favoriteProducts;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          children: <Widget>[
            ProfileWidget(
              user: user,
              onEditPressed: () => _edit(context, state, user),
            ),
            const SizedBox(height: AppConstants.spacingM),
            Row(
              children: <Widget>[
                Expanded(
                  child: _StatCard(
                    icon: Icons.favorite_outline,
                    label: 'Обране',
                    value: favorites.length,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingM),
                Expanded(
                  child: _StatCard(
                    icon: Icons.shopping_cart_outlined,
                    label: 'У кошику',
                    value: state.cartItemsCount,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingL),
            Text('Обрані товари', style: textTheme.titleMedium),
            const SizedBox(height: AppConstants.spacingS),
            if (favorites.isEmpty)
              const Text('Поки порожньо. Додайте товари з каталогу.')
            else
              for (final product in favorites)
                Card(
                  child: ListTile(
                    leading: Icon(AppIcons.resolve(product.iconKey)),
                    title: Text(product.title),
                    subtitle: Text(product.formattedPrice),
                    trailing: IconButton(
                      tooltip: 'Прибрати з обраного',
                      icon: const Icon(Icons.favorite),
                      onPressed: () => state.toggleFavorite(product),
                    ),
                  ),
                ),
            const SizedBox(height: AppConstants.spacingL),
            CustomButton(
              key: const ValueKey<String>('sign_out_button'),
              text: 'Вийти',
              style: CustomButtonStyle.danger,
              icon: const Icon(Icons.logout),
              onPressed: state.signOut,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          children: <Widget>[
            Icon(icon),
            const SizedBox(height: 4),
            Text('$value', style: textTheme.headlineMedium),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Діалог редагування профілю з валідацією форми.
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user});

  final User user;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      widget.user.copyWith(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Редагувати профіль'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              key: const ValueKey<String>('name_field'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Ім'я"),
              validator: User.validateName,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppConstants.spacingS),
            TextFormField(
              key: const ValueKey<String>('email_field'),
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: User.validateEmail,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          key: const ValueKey<String>('save_profile_button'),
          onPressed: _save,
          child: const Text('Зберегти'),
        ),
      ],
    );
  }
}
