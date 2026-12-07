import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title, style: AppTextStyles.body(context)),
      value: value,
      onChanged: onChanged,
    );
  }
}
