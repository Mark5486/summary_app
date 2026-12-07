import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';
import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: AppSizes.iconMedium,
        ),
        const SizedBox(width: AppSizes.paddingSmall),
        Expanded(child: Text(title, style: AppTextStyles.title(context))),
        if (trailing != null) trailing!,
      ],
    );
  }
}
