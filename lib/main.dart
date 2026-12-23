// Keep material.dart compatible with older Flutter installations.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'atmosphere.dart';
export 'models.dart';

const background = Color(0xff171b17);
const surface = Color(0xff20261f);
const line = Color(0xff41483b);
const ink = Color(0xfff2eddb);
const muted = Color(0xffb7bcaa);
const brass = Color(0xffebbd72);
const holiday = Color(0xffe6a19a);
const catalogWidth = 932.0;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    Guide(
      await loadHeroes(),
      prefs,
      items: await loadItems(),
      eventItems: await loadEventItems(),
    ),
  );
}

class Guide extends StatelessWidget {
  final List<Fighter> heroes;
  final List<StoreItem> items, eventItems;
  final SharedPreferences prefs;
  const Guide(
    this.heroes,
    this.prefs, {
    super.key,
    required this.items,
    this.eventItems = const [],
  });

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Deadlock Guide',
        theme: ThemeData(
          colorScheme: const ColorScheme.dark(
            primary: brass,
            onPrimary: background,
            surface: surface,
            onSurface: ink,
            onSurfaceVariant: muted,
            outline: line,
          ),
          scaffoldBackgroundColor: background,
          dividerColor: line,
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: ink,
            contentTextStyle: TextStyle(color: background),
          ),
        ),
        home: Catalog(heroes, items, prefs, eventItems: eventItems),
      );
}

enum Section { heroes, items, favorites }

class Catalog extends StatefulWidget {
  final List<Fighter> heroes;
  final List<StoreItem> items, eventItems;
  final SharedPreferences prefs;
  const Catalog(
    this.heroes,
    this.items,
    this.prefs, {
    super.key,
    this.eventItems = const [],
  });
  @override
  State<Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<Catalog> {
  final search = TextEditingController();
  final scroll = ScrollController();
  late final favorites =
      (widget.prefs.getStringList('favorites') ?? <String>[]).toSet();
  Section section = Section.heroes;
  String category = 'all';
  bool eventShop = false;
  int eventTier = 0;
  late final itemIndex = {for (final item in widget.items) item.id: item};

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void select(Section next) {
    if (section == next) return;
    FocusScope.of(context).unfocus();
    setState(() {
      section = next;
      search.clear();
      category = 'all';
      eventShop = false;
      eventTier = 0;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void selectShop(bool event) {
    if (eventShop == event) return;
    FocusScope.of(context).unfocus();
    setState(() {
      eventShop = event;
      search.clear();
      category = 'all';
      eventTier = 0;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> toggle(String name) async {
    setState(() {
      if (!favorites.add(name)) favorites.remove(name);
    });
    try {
      final saved = await widget.prefs.setStringList(
        'favorites',
        favorites.toList(),
      );
      if (!saved) throw StateError('save');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Избранное не сохранилось')),
        );
    }
  }

  void open(Fighter hero) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Details(
          hero,
          initial: favorites.contains(hero.name),
          toggle: () => toggle(hero.name),
          itemIndex: itemIndex,
        ),
      ),
    );
  }

  bool itemCategory(StoreItem i) => switch (category) {
        'all' => true,
        'brawl' => i.tier == 5,
        _ => i.category == category && i.tier < 5,
      };

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final margin =
        width > catalogWidth ? (width - catalogWidth) / 2 + 20 : 20.0;
    final shop = section == Section.items;
    final saved = section == Section.favorites;
    final query = search.text.trim();
    final heroPool = widget.heroes
        .where((h) => !saved || favorites.contains(h.name))
        .toList();
    final itemPool = eventShop
        ? widget.eventItems
            .where((i) => eventTier == 0 || i.tier == eventTier)
            .toList()
        : widget.items.where(itemCategory).toList();
    final heroes = heroPool.where((h) => h.matches(query)).toList();
    final items = itemPool.where((i) => i.matches(query)).toList();
    final count = shop ? items.length : heroes.length;
    final total = shop ? itemPool.length : heroPool.length;
    final heading = shop
        ? 'Предметы'
        : saved
            ? 'Избранное'
            : 'Герои Deadlock';
    final subtitle = shop
        ? eventShop
            ? 'Подарки с подвохом, без траты душ.'
            : 'Что брать, когда в кармане души.'
        : saved
            ? 'Те, к кому хочется вернуться.'
            : 'Кого пикнуть и что прожимать.';
    final twoColumns = width - margin * 2 >= 700;
    return Scaffold(
      body: Atmosphere(
        scene: shop ? MapScene.courtyard : MapScene.greenwich,
        child: SafeArea(
          child: Column(
            children: [
              const _Masthead(),
              Expanded(
                child: CustomScrollView(
                  controller: scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(margin, 28, margin, 6),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                heading,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.4,
                                  height: 1.08,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                _NavTab(
                                  'Герои',
                                  section == Section.heroes,
                                  () => select(Section.heroes),
                                ),
                                _NavTab(
                                  'Предметы',
                                  shop,
                                  () => select(Section.items),
                                ),
                                _NavTab(
                                  'Избранное',
                                  saved,
                                  () => select(Section.favorites),
                                ),
                              ],
                            ),
                            const Divider(height: 1),
                            if (shop && widget.eventItems.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  _ShopTab(
                                    'Магазин',
                                    !eventShop,
                                    () => selectShop(false),
                                  ),
                                  _ShopTab(
                                    'Ивент · Брокер',
                                    eventShop,
                                    () => selectShop(true),
                                    festive: true,
                                  ),
                                ],
                              ),
                              if (eventShop) ...[
                                const SizedBox(height: 12),
                                const _BrokerNotice(),
                              ],
                            ],
                            const SizedBox(height: 16),
                            TextField(
                              controller: search,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: surface,
                                isDense: true,
                                labelText: 'Поиск по имени',
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.never,
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: muted,
                                ),
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Очистить поиск',
                                        icon: const Icon(Icons.close),
                                        onPressed: () => setState(search.clear),
                                      ),
                                border: _inputBorder(line),
                                enabledBorder: _inputBorder(line),
                                focusedBorder: _inputBorder(brass),
                              ),
                            ),
                            if (shop && eventShop) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 7,
                                runSpacing: 4,
                                children: [
                                  for (var tier = 0; tier <= 4; tier++)
                                    ChoiceChip(
                                      label: Text(
                                        tier == 0 ? 'Все тиры' : 'Тир $tier',
                                      ),
                                      selected: eventTier == tier,
                                      showCheckmark: false,
                                      visualDensity: VisualDensity.compact,
                                      backgroundColor: surface,
                                      selectedColor: const Color(0xff593936),
                                      labelStyle: TextStyle(
                                        color:
                                            eventTier == tier ? holiday : muted,
                                      ),
                                      onSelected: (_) =>
                                          setState(() => eventTier = tier),
                                    ),
                                ],
                              ),
                            ] else if (shop) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 7,
                                runSpacing: 4,
                                children: [
                                  for (final entry in const {
                                    'all': 'Все',
                                    'weapon': 'Оружие',
                                    'vitality': 'Здоровье',
                                    'spirit': 'Спиритизм',
                                    'brawl': 'Street Brawl',
                                  }.entries)
                                    ChoiceChip(
                                      label: Text(entry.value),
                                      selected: category == entry.key,
                                      visualDensity: VisualDensity.compact,
                                      showCheckmark: false,
                                      selectedColor: const Color(0xff51452e),
                                      labelStyle: TextStyle(
                                        color: category == entry.key
                                            ? brass
                                            : muted,
                                      ),
                                      backgroundColor: surface,
                                      onSelected: (_) =>
                                          setState(() => category = entry.key),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 15),
                            Text(
                              query.isEmpty
                                  ? 'В списке: $total'
                                  : 'Найдено: $count из $total',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (count == 0)
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(margin, 24, margin, 24),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                saved && favorites.isEmpty
                                    ? 'Избранное пока пусто'
                                    : shop
                                        ? 'Предметы не найдены'
                                        : 'Герои не найдены',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                saved && favorites.isEmpty
                                    ? 'Нажми на звёздочку рядом с героем.'
                                    : 'Попробуй другое написание.',
                                style: const TextStyle(color: muted),
                              ),
                              TextButton(
                                onPressed: saved && favorites.isEmpty
                                    ? () => select(Section.heroes)
                                    : () => setState(search.clear),
                                child: Text(
                                  saved && favorites.isEmpty
                                      ? 'Открыть каталог'
                                      : 'Сбросить поиск',
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(margin, 0, margin, 32),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: twoColumns ? 2 : 1,
                            mainAxisExtent: width < 380 ? 110 : 92,
                            crossAxisSpacing: 24,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => shop
                                ? _ItemRow(
                                    items[index],
                                    onTap: () =>
                                        showItem(context, items[index]),
                                  )
                                : _HeroRow(
                                    heroes[index],
                                    favorites.contains(heroes[index].name),
                                    () => open(heroes[index]),
                                    () => toggle(heroes[index].name),
                                  ),
                            childCount: count,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopTab extends StatelessWidget {
  final String label;
  final bool selected, festive;
  final VoidCallback onTap;
  const _ShopTab(this.label, this.selected, this.onTap, {this.festive = false});
  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: festive
              ? holiday
              : selected
                  ? brass
                  : muted,
          backgroundColor: selected
              ? (festive ? const Color(0xff452e2c) : const Color(0xff393328))
              : surface,
          side: BorderSide(
            color: festive
                ? const Color(0xffac615b)
                : selected
                    ? brass
                    : line,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          visualDensity: VisualDensity.compact,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      );
}

class _BrokerNotice extends StatelessWidget {
  const _BrokerNotice();
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xff302624),
          border: Border(left: BorderSide(color: holiday, width: 3)),
        ),
        padding: const EdgeInsets.all(12),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Зимний Брокер · 22.12.2026',
              style: TextStyle(color: holiday, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'Предметы временные. В обычке и рейтинге Брокер даёт по подарку на 7, 14, 21 и 28-й минутах. В Brawl можно взять подарок каждый раунд. Души не нужны, но у каждой шмотки есть случайный штраф к характеристикам.',
              style: TextStyle(color: ink, fontSize: 13, height: 1.35),
            ),
          ],
        ),
      );
}

OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: color),
    );

class _Masthead extends StatelessWidget {
  const _Masthead();
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: line)),
          color: background,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: catalogWidth - 40),
            child: SizedBox(
              height: 55,
              child: Row(
                children: [
                  Image.asset('assets/ui/deadlock_logo.png',
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'DEADLOCK GUIDE',
                      style: TextStyle(
                        fontSize: 13,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _NavTab extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;
  const _NavTab(this.title, this.selected, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Semantics(
          selected: selected,
          child: TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: selected ? brass : muted,
              shape: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 2),
              minimumSize: const Size(0, 44),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected ? brass : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      );
}

class _Art extends StatelessWidget {
  final String path;
  final BoxFit fit;
  const _Art(this.path, {this.fit = BoxFit.cover});
  @override
  Widget build(BuildContext context) => ColoredBox(
        color: surface,
        child: Image.asset(
          path,
          fit: fit,
          alignment: Alignment.topCenter,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.image_not_supported_outlined,
                color: muted, size: 25),
          ),
        ),
      );
}

/// Vyper's portrait has a deliberately hidden joke on desktop hover.
/// Holding the portrait on a touch screen reveals the same image.
class _HeroPortrait extends StatefulWidget {
  final Fighter hero;
  const _HeroPortrait(this.hero, {super.key});
  @override
  State<_HeroPortrait> createState() => _HeroPortraitState();
}

class _HeroPortraitState extends State<_HeroPortrait> {
  bool hovering = false, holding = false;
  @override
  Widget build(BuildContext context) {
    if (widget.hero.name != 'Vyper') return _Art(widget.hero.portrait);
    final reveal = hovering || holding;
    return MouseRegion(
      key: const ValueKey('portrait-Vyper'),
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => hovering = true),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
        onLongPressStart: (_) => setState(() => holding = true),
        onLongPressEnd: (_) => setState(() => holding = false),
        onLongPressCancel: () => setState(() => holding = false),
        child: reveal
            ? const KeyedSubtree(
                key: ValueKey('vyper-easter'),
                child: _Art('assets/ui/vyper_easter.png'),
              )
            : _Art(widget.hero.portrait),
      ),
    );
  }
}

class _SoulPrice extends StatelessWidget {
  final StoreItem item;
  final double fontSize;
  const _SoulPrice(this.item, {required this.fontSize});

  @override
  Widget build(BuildContext context) {
    if (item.tier == 5) {
      return Text(
        'Street Brawl',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: brass, fontSize: fontSize),
      );
    }
    const soulColor = Color(0xffa4efda);
    return Semantics(
      label: item.event ? 'Тир ${item.tier}, бесплатно' : '${item.cost} душ',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.event) ...[
            Text(
              'Тир ${item.tier} · ',
              style: TextStyle(color: holiday, fontSize: fontSize),
            ),
          ],
          Image.asset(
            'assets/ui/soul.png',
            width: fontSize * .65,
            height: fontSize * 1.24,
            fit: BoxFit.contain,
            color: soulColor,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 4),
          Text(
            '${item.cost}',
            style: TextStyle(
              color: soulColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroRow extends StatelessWidget {
  final Fighter hero;
  final bool selected;
  final VoidCallback open, toggle;
  const _HeroRow(this.hero, this.selected, this.open, this.toggle);
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: open,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 66,
                        height: 78,
                        child: _HeroPortrait(hero, key: ValueKey(hero.name)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hero.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hero.role,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(color: muted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: muted, size: 19),
                    ],
                  ),
                ),
              ),
            ),
            Star(selected, toggle),
          ],
        ),
      );
}

class Star extends StatelessWidget {
  final bool selected;
  final VoidCallback toggle;
  const Star(this.selected, this.toggle, {super.key});
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: selected ? 'Убрать из избранного' : 'В избранное',
        onPressed: toggle,
        isSelected: selected,
        icon: const Icon(Icons.star_border, color: muted),
        selectedIcon: const Icon(Icons.star, color: brass),
      );
}

Color _itemColor(StoreItem item) {
  if (item.tier == 5) return brass;
  return switch (item.category) {
    'weapon' => const Color(0xffedb27b),
    'vitality' => const Color(0xffb5c98d),
    _ => const Color(0xffc7b1ee),
  };
}

class _ItemRow extends StatelessWidget {
  final StoreItem item;
  final VoidCallback onTap;
  const _ItemRow(this.item, {required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Row(
              children: [
                SizedBox(
                  width: 67,
                  height: 67,
                  child: _Art(item.icon, fit: BoxFit.contain),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _SoulPrice(item, fontSize: 13),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted, size: 19),
              ],
            ),
          ),
        ),
      );
}

void showItem(BuildContext context, StoreItem item) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => ItemDetails(item)));

class ItemDetails extends StatelessWidget {
  final StoreItem item;
  const ItemDetails(this.item, {super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: _bar('Предмет'),
        body: Atmosphere(
          scene: MapScene.courtyard,
          child: SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 94,
                              height: 94,
                              child: _Art(item.icon, fit: BoxFit.contain),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      height: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  if (item.ru != item.name)
                                    Text(
                                      item.ru,
                                      style: const TextStyle(color: muted),
                                    ),
                                  _SoulPrice(item, fontSize: 16),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          '${item.categoryName} · ${item.tier == 5 ? 'легендарный' : "тир ${item.tier}"} · ${item.active ? 'активный' : 'пассивный'}',
                          style: TextStyle(color: _itemColor(item)),
                        ),
                        const Divider(height: 28),
                        const _Heading('Что даёт'),
                        const SizedBox(height: 8),
                        Text(
                          item.description,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.55,
                            color: ink,
                          ),
                        ),
                        if (item.event) ...[
                          const SizedBox(height: 20),
                          const Divider(height: 20),
                          Text(
                            'Ивент · Брокер · с ${item.tier * 7}:00',
                            style: const TextStyle(
                              color: holiday,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.brawlAvailable
                                ? 'Может выпасть в Street Brawl.'
                                : 'Не выпадает в Street Brawl.',
                            style: const TextStyle(color: muted),
                          ),
                          if (item.eventNote.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              item.eventNote,
                              style: const TextStyle(color: muted),
                            ),
                          ],
                          const SizedBox(height: 6),
                          const Text(
                            'Подарок занимает отдельный слот и получает случайный штраф. В обычном магазине не продаётся.',
                            style: TextStyle(color: muted),
                          ),
                        ],
                        if (item.tier == 5) ...[
                          const SizedBox(height: 20),
                          const Text(
                            'Только в Street Brawl. В обычном магазине этого предмета нет.',
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

AppBar _bar(String title, {List<Widget>? actions}) => AppBar(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      title: Text(title, style: const TextStyle(fontSize: 15, color: muted)),
      actions: actions,
    );

class Details extends StatefulWidget {
  final Fighter fighter;
  final bool initial;
  final VoidCallback toggle;
  final Map<String, StoreItem> itemIndex;
  const Details(
    this.fighter, {
    required this.initial,
    required this.toggle,
    required this.itemIndex,
    super.key,
  });
  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late bool selected = widget.initial;
  @override
  Widget build(BuildContext context) {
    final hero = widget.fighter;
    return Scaffold(
      appBar: _bar(
        'Профиль героя',
        actions: [
          Star(selected, () {
            setState(() => selected = !selected);
            widget.toggle();
          }),
          const SizedBox(width: 8),
        ],
      ),
      body: Atmosphere(
        scene: MapScene.park,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: surface,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 118,
                              height: 150,
                              child: _HeroPortrait(
                                hero,
                                key: ValueKey(hero.name),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hero.name,
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        height: 1.06,
                                        letterSpacing: -.8,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    if (hero.ru != hero.name)
                                      Text(
                                        hero.ru,
                                        style: const TextStyle(
                                          color: muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    const SizedBox(height: 5),
                                    Text(
                                      hero.role,
                                      style: const TextStyle(
                                        color: brass,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _Heading('Как играть'),
                      const SizedBox(height: 6),
                      Text(
                        hero.tip,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 16,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const _Heading('Способности'),
                      const SizedBox(height: 8),
                      for (var index = 0; index < hero.skills.length; index++)
                        _AbilityRow(hero.skills[index], index + 1),
                      const Divider(height: 1),
                      const SizedBox(height: 26),
                      const _Heading('Что взять на героя'),
                      const SizedBox(height: 5),
                      const Text(
                        'Пара идей, от которых можно оттолкнуться.',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      for (final r in hero.build)
                        _RecommendationRow(r, widget.itemIndex[r.itemId]!),
                      const SizedBox(height: 24),
                      const _Heading('Что взять против него'),
                      const SizedBox(height: 5),
                      const Text(
                        'По ситуации: смотри, через что он играет.',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      for (final r in hero.counter)
                        _RecommendationRow(r, widget.itemIndex[r.itemId]!),
                      const SizedBox(height: 16),
                      const Text(
                        'Предметы подбирай по ситуации, а не по одному и тому же билду.',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AbilityRow extends StatelessWidget {
  final Ability skill;
  final int index;
  const _AbilityRow(this.skill, this.index);
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: _Art(skill.icon, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$index',
                      style: const TextStyle(color: brass, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skill.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 17,
                        ),
                      ),
                      if (skill.ru != skill.name)
                        Text(
                          skill.ru,
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        skill.description,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _RecommendationRow extends StatelessWidget {
  final Recommendation recommendation;
  final StoreItem item;
  const _RecommendationRow(this.recommendation, this.item);
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showItem(context, item),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: line)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: _Art(item.icon, fit: BoxFit.contain),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        recommendation.reason,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted, size: 18),
              ],
            ),
          ),
        ),
      );
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);
  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
      );
}
