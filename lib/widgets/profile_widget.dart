import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/constants.dart';
import '../utils/themes.dart';
import 'custom_button.dart';

/// Reusable профільний віджет (StatelessWidget).
///
/// * показує аватар (ініціали), ім'я та email;
/// * [isCompact] - рядок для списків; інакше - розгорнута картка з роллю
///   та кнопкою "Редагувати";
/// * стилізується через [ProfileWidgetTheme] (ThemeExtension);
/// * responsive: розгорнута картка на широких екранах (>= 600 px)
///   розкладається горизонтально.
///
/// Приклад:
/// ```dart
/// ProfileWidget(user: user, onEditPressed: () => edit(user))
/// ProfileWidget(user: user, isCompact: true)
/// ```
class ProfileWidget extends StatelessWidget {
  const ProfileWidget({
    super.key,
    required this.user,
    this.onEditPressed,
    this.isCompact = false,
  });

  final User user;
  final VoidCallback? onEditPressed;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.extension<ProfileWidgetTheme>() ??
        ProfileWidgetTheme.fromScheme(theme.colorScheme);

    return Container(
      padding: EdgeInsets.all(
        isCompact ? AppConstants.spacingS + 4 : AppConstants.spacingM,
      ),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(style.borderRadius),
      ),
      child: isCompact
          ? _buildCompact(context, style)
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= AppConstants.tabletBreakpoint;
                return isWide
                    ? _buildWide(context, style)
                    : _buildNarrow(context, style);
              },
            ),
    );
  }

  Widget _avatar(ProfileWidgetTheme style, {required double radius}) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Color(user.avatarColor),
      child: Text(
        user.initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context, ProfileWidgetTheme style) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        _avatar(style, radius: style.compactAvatarRadius),
        const SizedBox(width: AppConstants.spacingM - 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                user.name,
                style: textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                user.email,
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (onEditPressed != null)
          IconButton(
            tooltip: 'Редагувати профіль',
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEditPressed,
          ),
      ],
    );
  }

  Widget _details(BuildContext context, {required CrossAxisAlignment align}) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          user.name,
          style: textTheme.titleLarge,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: textTheme.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppConstants.spacingS),
        Chip(
          label: Text(user.role),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _editButton() {
    return CustomButton(
      text: 'Редагувати',
      style: CustomButtonStyle.outline,
      icon: const Icon(Icons.edit_outlined),
      onPressed: onEditPressed,
    );
  }

  /// Вузький екран: все в колонку по центру.
  Widget _buildNarrow(BuildContext context, ProfileWidgetTheme style) {
    return Column(
      key: const ValueKey<String>('profile_narrow_layout'),
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _avatar(style, radius: style.avatarRadius),
        const SizedBox(height: AppConstants.spacingM),
        _details(context, align: CrossAxisAlignment.center),
        if (onEditPressed != null) ...<Widget>[
          const SizedBox(height: AppConstants.spacingM),
          _editButton(),
        ],
      ],
    );
  }

  /// Широкий екран: аватар ліворуч, дані по центру, кнопка праворуч.
  Widget _buildWide(BuildContext context, ProfileWidgetTheme style) {
    return Row(
      key: const ValueKey<String>('profile_wide_layout'),
      children: <Widget>[
        _avatar(style, radius: style.avatarRadius),
        const SizedBox(width: AppConstants.spacingL),
        Expanded(
          child: _details(context, align: CrossAxisAlignment.start),
        ),
        if (onEditPressed != null) _editButton(),
      ],
    );
  }
}
