import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/accessibility/accessibility_cubit.dart';
import '../../../../core/accessibility/accessibility_state.dart';
import '../../../../core/localization/cubit/locale_cubit.dart';
import '../../../../core/localization/cubit/locale_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/cubit/theme_cubit.dart';
import '../../../../core/theme/cubit/theme_state.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/gen/app_localizations.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ResponsiveCenter(
            maxWidth: 560,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return Card(
                      child: SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: Text(
                          s.darkMode,
                          style: AppTextStyles.body(context),
                        ),
                        value: themeState.mode == ThemeMode.dark,
                        onChanged: (_) => context.read<ThemeCubit>().toggle(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                BlocBuilder<AccessibilityCubit, AccessibilityState>(
                  builder: (context, access) {
                    final cubit = context.read<AccessibilityCubit>();
                    return Card(
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const Icon(Icons.format_size),
                            title: Text(
                              s.largeText,
                              style: AppTextStyles.body(context),
                            ),
                            value: access.largeText,
                            onChanged: cubit.setLargeText,
                          ),
                          SwitchListTile(
                            secondary: const Icon(Icons.contrast),
                            title: Text(
                              s.highContrast,
                              style: AppTextStyles.body(context),
                            ),
                            value: access.highContrast,
                            onChanged: cubit.setHighContrast,
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                BlocBuilder<LocaleCubit, LocaleState>(
                  builder: (context, localeState) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.language),
                                const SizedBox(width: 16),
                                Text(
                                  s.language,
                                  style: AppTextStyles.body(context),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SegmentedButton<String>(
                              segments: [
                                ButtonSegment(
                                  value: 'ar',
                                  label: Text(s.arabic),
                                  icon: const Icon(Icons.translate),
                                ),
                                ButtonSegment(
                                  value: 'en',
                                  label: Text(s.english),
                                  icon: const Icon(Icons.abc),
                                ),
                              ],
                              selected: {localeState.languageCode},
                              onSelectionChanged: (selection) {
                                context.read<LocaleCubit>().setLanguage(
                                  selection.first,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
