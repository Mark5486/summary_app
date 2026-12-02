import 'package:flutter/material.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../l10n/gen/app_localizations.dart';
import '../constants/app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
        return MaterialPageRoute(builder: (_) => const HomePage());
      default:
        return MaterialPageRoute(
          builder: (context) {
            final strings = AppLocalizations.of(context);
            return Scaffold(
              appBar: AppBar(title: Text(strings.notFoundTitle)),
              body: Center(child: Text(strings.notFoundMessage)),
            );
          },
        );
    }
  }
}
