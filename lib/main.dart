import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/accessibility/accessibility_cubit.dart';
import 'core/accessibility/accessibility_state.dart';
import 'core/constants/app_routes.dart';
import 'core/di/service_locator.dart';
import 'core/localization/cubit/locale_cubit.dart';
import 'core/localization/cubit/locale_state.dart';
import 'core/routes/app_router.dart';
import 'core/services/bloc_observer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/theme/cubit/theme_state.dart';
import 'core/widgets/app_scroll_behavior.dart';
import 'l10n/gen/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    Bloc.observer = const AppBlocObserver();
  }

  await setupServiceLocator();

  final themeCubit = getIt<ThemeCubit>();
  final localeCubit = getIt<LocaleCubit>();
  await themeCubit.ensureLoaded();
  await localeCubit.ensureLoaded();
  final accessibilityCubit = getIt<AccessibilityCubit>();
  await accessibilityCubit.ensureLoaded();

  runApp(
    BesbasaApp(
      themeCubit: themeCubit,
      localeCubit: localeCubit,
      accessibilityCubit: accessibilityCubit,
    ),
  );
}

class BesbasaApp extends StatelessWidget {
  final ThemeCubit themeCubit;
  final LocaleCubit localeCubit;
  final AccessibilityCubit accessibilityCubit;

  const BesbasaApp({
    super.key,
    required this.themeCubit,
    required this.localeCubit,
    required this.accessibilityCubit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<AccessibilityCubit>.value(value: accessibilityCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              return BlocBuilder<AccessibilityCubit, AccessibilityState>(
                builder: (context, access) => MaterialApp(
                  title: 'Summary App',
                  debugShowCheckedModeBanner: false,

                  scrollBehavior: const AppScrollBehavior(),

                  locale: Locale(localeState.languageCode),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,

                  builder: (context, child) {
                    final media = MediaQuery.of(context);
                    final scaler = access.largeText
                        ? TextScaler.linear(
                            (media.textScaler.scale(1.0) * access.textScale)
                                .clamp(1.0, 2.2)
                                .toDouble(),
                          )
                        : media.textScaler;
                    return MediaQuery(
                      data: media.copyWith(textScaler: scaler),
                      child: child ?? const SizedBox.shrink(),
                    );
                  },
                  theme: ContrastTheme.apply(
                    LightTheme.theme,
                    enabled: access.highContrast,
                  ),
                  darkTheme: ContrastTheme.apply(
                    DarkTheme.theme,
                    enabled: access.highContrast,
                  ),
                  themeMode: themeState.mode,

                  initialRoute: AppRoutes.initial,
                  onGenerateRoute: AppRouter.onGenerateRoute,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
