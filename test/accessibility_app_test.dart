import 'package:besbasa/core/accessibility/accessibility_cubit.dart';
import 'package:besbasa/core/localization/cubit/locale_cubit.dart';
import 'package:besbasa/core/services/local_storage_service.dart';
import 'package:besbasa/core/theme/cubit/theme_cubit.dart';
import 'package:besbasa/core/utils/service_locator.dart';
import 'package:besbasa/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AccessibilityCubit> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = LocalStorageServiceImpl(prefs);
    await getIt.reset();
    await setupServiceLocator();

    final themeCubit = ThemeCubit(storage);
    final localeCubit = LocaleCubit(storage);
    final accessibility = AccessibilityCubit(storage);
    await themeCubit.ensureLoaded();
    await localeCubit.ensureLoaded();
    await accessibility.ensureLoaded();

    await tester.pumpWidget(
      BesbasaApp(
        themeCubit: themeCubit,
        localeCubit: localeCubit,
        accessibilityCubit: accessibility,
      ),
    );
    await tester.pumpAndSettle();
    return accessibility;
  }

  double scaleOf(WidgetTester tester) => MediaQuery.of(
    tester.element(find.byType(NavigationBar)),
  ).textScaler.scale(10);

  testWidgets('الخط الكبير بيكبّر النص في التطبيق كله', (tester) async {
    final accessibility = await pumpApp(tester);
    expect(scaleOf(tester), 10);
    await accessibility.setLargeText(true);
    await tester.pumpAndSettle();
    expect(scaleOf(tester), closeTo(13, 0.001));
  });

  testWidgets('التباين العالي بيغيّر ألوان الثيم', (tester) async {
    final accessibility = await pumpApp(tester);
    await accessibility.setHighContrast(true);
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.colorScheme.onSurface, Colors.black);
    expect(app.darkTheme!.colorScheme.surface, Colors.black);
  });

  testWidgets('مفتاحين في الإعدادات بيشغّلوا الخيارين', (tester) async {
    final accessibility = await pumpApp(tester);
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('خط أكبر'), findsOneWidget);
    expect(find.text('تباين أعلى'), findsOneWidget);

    await tester.tap(find.text('خط أكبر'));
    await tester.pumpAndSettle();
    expect(accessibility.state.largeText, isTrue);

    await tester.tap(find.text('تباين أعلى'));
    await tester.pumpAndSettle();
    expect(accessibility.state.highContrast, isTrue);
  });
}
