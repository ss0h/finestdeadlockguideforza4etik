import 'dart:ui' show PointerDeviceKind;
import 'package:deadlock_guide/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Полные данные и локальные ресурсы', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final heroes = await loadHeroes();
    final items = await loadItems();
    expect(heroes.length, 44);
    expect(items.length, 173);
    expect(items.where((i) => i.tier == 5).length, 17);
    expect(heroes.expand((h) => h.skills).length, 176);
    final ids = items.map((i) => i.id).toSet();
    for (final h in heroes) {
      expect(h.skills.length, 4);
      expect(h.build.length, 2);
      expect(h.counter.length, 2);
      expect(h.build.followedBy(h.counter).every((r) => ids.contains(r.itemId)),
          true);
      expect((await rootBundle.load(h.portrait)).lengthInBytes, greaterThan(0));
      for (final a in h.skills) {
        expect((await rootBundle.load(a.icon)).lengthInBytes, greaterThan(0));
      }
    }
    for (final i in items) {
      expect((await rootBundle.load(i.icon)).lengthInBytes, greaterThan(0));
    }
  });

  testWidgets('Поиск, профиль, предметы и избранное', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final heroes = (await tester.runAsync(loadHeroes))!;
    final items = (await tester.runAsync(loadItems))!;
    await tester.pumpWidget(Guide(heroes, prefs, items: items));
    await tester.enterText(find.byType(TextField), 'хейз');
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 1 из 44'), findsOneWidget);
    await tester.tap(find.text('Haze'));
    await tester.pumpAndSettle();
    expect(find.text('Sleep Dagger'), findsOneWidget);
    await tester.tap(find.byTooltip('В избранное'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('favorites'), ['Haze']);

    await tester.scrollUntilVisible(find.text('Metal Skin'), 200,
        scrollable: find.byType(Scrollable));
    await tester.tap(find.text('Metal Skin'));
    await tester.pumpAndSettle();
    expect(find.text('Что даёт'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Избранное'));
    await tester.pumpAndSettle();
    expect(find.text('Haze'), findsOneWidget);
    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(find.text('Избранное пока пусто'), findsOneWidget);

    await tester.tap(find.text('Предметы'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 173'), findsOneWidget);
    await tester.tap(find.text('Street Brawl'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 17'), findsOneWidget);
    await tester.tap(find.text('Все'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'metal skin');
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 1 из 173'), findsOneWidget);
    await tester.tap(find.text('Metal Skin'));
    await tester.pumpAndSettle();
    expect(find.text('Что даёт'), findsOneWidget);
  });

  testWidgets('Узкий экран: вкладки, длинные имена и фильтры', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final heroes = (await tester.runAsync(loadHeroes))!;
    final items = (await tester.runAsync(loadItems))!;
    await tester.pumpWidget(Guide(heroes, prefs, items: items));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField), 'deadman danny');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deadman Danny'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Предметы'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('Пасхалка Vyper открывается только при наведении',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final heroes = (await tester.runAsync(loadHeroes))!;
    final items = (await tester.runAsync(loadItems))!;
    await tester.pumpWidget(Guide(heroes, prefs, items: items));
    await tester.enterText(find.byType(TextField), 'vyper');
    await tester.pumpAndSettle();
    final portrait = find.byKey(const ValueKey('portrait-Vyper'));
    expect(portrait, findsOneWidget);
    expect(find.byKey(const ValueKey('vyper-easter')), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(0, 0));
    await mouse.moveTo(tester.getCenter(portrait));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vyper-easter')), findsOneWidget);
    await mouse.moveTo(const Offset(0, 0));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vyper-easter')), findsNothing);
    await mouse.removePointer();
    await tester.tap(find.text('Vyper'));
    await tester.pumpAndSettle();
    await tester.longPress(find.byKey(const ValueKey('portrait-Vyper')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  test('Локальные фоны, валюта и пасхалка', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final path in [
      'assets/scene/greenwich.webp',
      'assets/scene/central_park.webp',
      'assets/scene/courtyard.webp',
      'assets/ui/soul.png',
      'assets/ui/vyper_easter.png',
    ]) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
    }
  });
}
