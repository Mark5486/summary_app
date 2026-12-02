import 'package:besbasa/features/summarize/presentation/pages/capture_page.dart';
import 'package:besbasa/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sizes = [Size(390, 844), Size(844, 390), Size(820, 1180)];

  for (final size in sizes) {
    for (final scale in [1.0, 1.6]) {
      testWidgets('CapturePage fits ${size.width}x${size.height} x$scale', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const CapturePage(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(tester.takeException(), isNull);
        expect(find.byType(CapturePage), findsOneWidget);
      });
    }
  }
}
