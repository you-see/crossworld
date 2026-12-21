import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/models.dart';

class DataRepository {
  final List<Country> countries = [];
  final Map<String, CountryContent> content = {};

  Future<void> load() async {
    final cj = json.decode(
            await rootBundle.loadString('assets/data/countries.json'))
        as List;
    countries
      ..clear()
      ..addAll(cj.map((e) => Country.fromJson(e as Map<String, dynamic>)));

    final lj = json.decode(await rootBundle.loadString('assets/data/levels.json'))
        as Map<String, dynamic>;
    content.clear();
    (lj['countries'] as Map<String, dynamic>).forEach((iso, v) {
      content[iso] = CountryContent.fromJson(v as Map<String, dynamic>);
    });
  }

  bool hasLevels(Country c) => content.containsKey(c.iso3);

  /// کشورهای دارای مرحله، به ترتیب فایل countries.json
  List<Country> get playable => countries.where(hasLevels).toList();

  /// کشورها: اول قابل‌بازی‌ها، بعد «به‌زودی»ها
  List<Country> get ordered => [
        ...playable,
        ...countries.where((c) => !hasLevels(c)),
      ];
}
