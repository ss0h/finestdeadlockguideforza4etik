import 'dart:convert';

import 'package:flutter/services.dart';

String normalized(String s) => s.toLowerCase().replaceAll('ё', 'е').trim();

class Ability {
  final String name, ru, description, icon;
  Ability.fromJson(Map<String, dynamic> data)
    : name = data['name'],
      ru = data['ru'],
      description = data['description'],
      icon = data['icon'];
}

class Recommendation {
  final String itemId, reason;
  Recommendation.fromJson(Map<String, dynamic> data)
    : itemId = data['itemId'],
      reason = data['reason'];
}

class Fighter {
  final String name, ru, aliases, role, tip, portrait;
  final List<Ability> skills;
  final List<Recommendation> build, counter;
  Fighter.fromJson(Map<String, dynamic> data)
    : name = data['name'],
      ru = data['ru'],
      aliases = data['aliases'],
      role = data['role'],
      tip = data['tip'],
      portrait = data['portrait'],
      skills = (data['skills'] as List)
          .map((e) => Ability.fromJson(e))
          .toList(),
      build = (data['build'] as List)
          .map((e) => Recommendation.fromJson(e))
          .toList(),
      counter = (data['counter'] as List)
          .map((e) => Recommendation.fromJson(e))
          .toList();

  bool matches(String query) =>
      normalized('$name $ru $aliases').contains(normalized(query));
}

class StoreItem {
  final String id, name, ru, category, description, icon;
  final int tier, cost;
  final bool active, event, brawlAvailable;
  final String eventNote, aliases;
  StoreItem.fromJson(Map<String, dynamic> data)
    : id = data['id'],
      name = data['name'],
      ru = data['ru'],
      category = data['category'],
      description = data['description'],
      icon = data['icon'],
      tier = data['tier'],
      cost = data['cost'],
      active = data['active'],
      event = data['event'] ?? false,
      brawlAvailable = data['brawlAvailable'] ?? true,
      eventNote = data['eventNote'] ?? '',
      aliases = data['aliases'] ?? '';

  String get categoryName => switch (category) {
    'weapon' => 'Оружие',
    'vitality' => 'Здоровье',
    'spirit' => 'Спиритизм',
    _ => category,
  };
  bool matches(String query) =>
      normalized('$name $ru $aliases').contains(normalized(query));
}

Future<List<Fighter>> loadHeroes() async {
  final raw = await rootBundle.loadString('assets/heroes.json');
  return (jsonDecode(raw) as List).map((e) => Fighter.fromJson(e)).toList();
}

Future<List<StoreItem>> loadItems() async {
  final raw = await rootBundle.loadString('assets/items.json');
  return (jsonDecode(raw) as List).map((e) => StoreItem.fromJson(e)).toList();
}

Future<List<StoreItem>> loadEventItems() async {
  final raw = await rootBundle.loadString('assets/event_items.json');
  return (jsonDecode(raw) as List).map((e) => StoreItem.fromJson(e)).toList();
}
