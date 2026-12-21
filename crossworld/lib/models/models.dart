/// یکسان‌سازی حروف عربی/فارسی و حذف فاصله و نیم‌فاصله
String normalizeFa(String s) {
  return s
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('\u200c', '')
      .replaceAll('\u200f', '')
      .replaceAll('\u200e', '')
      .replaceAll(' ', '');
}

int cellKey(int r, int c) => r * 100 + c;

class Country {
  final String nameFa, nameEn, capitalFa, capitalEn;
  final String currencyFa, currencyEn, currencyCode, timeZone, iso3;
  final bool hasMap;

  const Country({
    required this.nameFa,
    required this.nameEn,
    required this.capitalFa,
    required this.capitalEn,
    required this.currencyFa,
    required this.currencyEn,
    required this.currencyCode,
    required this.timeZone,
    required this.iso3,
    required this.hasMap,
  });

  factory Country.fromJson(Map<String, dynamic> j) => Country(
        nameFa: j['name_fa'] as String,
        nameEn: j['name_en'] as String,
        capitalFa: j['capital_fa'] as String,
        capitalEn: j['capital_en'] as String,
        currencyFa: j['currency_fa'] as String,
        currencyEn: j['currency_en'] as String,
        currencyCode: j['currency_code'] as String,
        timeZone: j['time_zone'] as String,
        iso3: j['iso3'] as String,
        hasMap: (j['has_map'] as bool?) ?? false,
      );

  String? get mapAsset => hasMap ? 'assets/maps/$iso3.webp' : null;
}

class WordEntry {
  final String word; // نرمال‌شده
  final String clue;
  final int row, col;
  final bool horizontal;

  WordEntry({
    required String word,
    required this.clue,
    required this.row,
    required this.col,
    required this.horizontal,
  }) : word = normalizeFa(word);

  int get length => word.length;

  /// کلید خانه‌های این کلمه به ترتیب حروف
  List<int> get cellKeys => List.generate(
        length,
        (i) => horizontal ? cellKey(row, col + i) : cellKey(row + i, col),
      );

  factory WordEntry.fromJson(Map<String, dynamic> j) => WordEntry(
        word: j['w'] as String,
        clue: (j['c'] as String?) ?? '',
        row: j['r'] as int,
        col: j['col'] as int,
        horizontal: (j['d'] as String) == 'h',
      );
}

class Stage {
  final String name;
  final List<String> grid; // '.' سفید ، 'X' سیاه
  final List<WordEntry> words;

  Stage({required this.name, required this.grid, required this.words});

  int get rows => grid.length;
  int get cols => grid.isEmpty ? 0 : grid.first.length;

  factory Stage.fromJson(Map<String, dynamic> j) => Stage(
        name: (j['name'] as String?) ?? '',
        grid: (j['grid'] as List).cast<String>(),
        words: (j['words'] as List)
            .map((e) => WordEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CountryContent {
  final String funFact;
  final List<Stage> stages;
  CountryContent({required this.funFact, required this.stages});

  factory CountryContent.fromJson(Map<String, dynamic> j) => CountryContent(
        funFact: (j['fun_fact'] as String?) ?? '',
        stages: (j['stages'] as List)
            .map((e) => Stage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
