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
      expect(
        h.build.followedBy(h.counter).every((r) => ids.contains(r.itemId)),
        true,
      );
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

    await tester.scrollUntilVisible(
      find.text('Metal Skin'),
      200,
      scrollable: find.byType(Scrollable),
    );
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
    expect(
        find.byWidgetPredicate((w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/ui/deadlock_logo.png'),
        findsOneWidget);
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
  testWidgets('Пасхалка Vyper открывается только при наведении', (
    tester,
  ) async {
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
      'assets/ui/deadlock_logo.png',
      'assets/ui/vyper_easter.png',
    ]) {
      expect((await rootBundle.load(path)).lengthInBytes, greaterThan(0));
    }
  });
  test('67 ивентовых предметов, локальные иконки и ограничения', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final event = await loadEventItems();
    final normal = await loadItems();
    expect(event.length, 67);
    expect(event.map((i) => i.id).toSet().length, 67);
    expect(
      event
          .map((i) => i.id)
          .toSet()
          .intersection(normal.map((i) => i.id).toSet()),
      isEmpty,
    );
    expect(
      [
        for (var tier = 1; tier <= 4; tier++)
          event.where((i) => i.tier == tier).length,
      ],
      [14, 16, 19, 18],
    );
    expect(event.where((i) => !i.brawlAvailable).length, 11);
    for (final item in event) {
      expect(item.event, isTrue);
      expect(item.cost, 0);
      expect(item.description, isNotEmpty);
      expect((await rootBundle.load(item.icon)).lengthInBytes, greaterThan(0));
    }
  });

  testWidgets('Вкладка Брокера, тиры, поиск и возврат в магазин', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final heroes = (await tester.runAsync(loadHeroes))!;
    final items = (await tester.runAsync(loadItems))!;
    final eventItems = (await tester.runAsync(loadEventItems))!;
    await tester.pumpWidget(
      Guide(heroes, prefs, items: items, eventItems: eventItems),
    );
    await tester.tap(find.text('Предметы'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 173'), findsOneWidget);
    await tester.tap(find.text('Ивент · Брокер'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 67'), findsOneWidget);
    await tester.tap(find.text('Тир 4'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 18'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'письмо санте');
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 1 из 18'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Letter to Santa'), 150,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Letter to Santa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('шесть минут'), findsOneWidget);
    expect(find.text('Не выпадает в Street Brawl.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Магазин'));
    await tester.tap(find.text('Магазин'));
    await tester.pumpAndSettle();
    expect(find.text('В списке: 173'), findsOneWidget);
  });

  testWidgets('Ивент на узком экране', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final heroes = (await tester.runAsync(loadHeroes))!;
    final items = (await tester.runAsync(loadItems))!;
    final eventItems = (await tester.runAsync(loadEventItems))!;
    await tester.pumpWidget(
      Guide(heroes, prefs, items: items, eventItems: eventItems),
    );
    await tester.tap(find.text('Предметы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ивент · Брокер'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Christmas Cracker'), 250,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Christmas Cracker'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  test('Тексты справочника без длинных тире', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final path in [
      'assets/heroes.json',
      'assets/items.json',
      'assets/event_items.json',
    ]) {
      final raw = await rootBundle.loadString(path);
      expect(raw.contains(RegExp(r'[\u2013\u2014]')), isFalse, reason: path);
    }
  });
}
