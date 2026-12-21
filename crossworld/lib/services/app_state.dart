import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import 'sound_service.dart';

/// وضعیت کلی بازی (سکه، امتیاز، مدال‌ها، تنظیمات) با ذخیره‌ی خودکار
class AppState extends ChangeNotifier {
  SharedPreferences? _p;

  int coins = Config.startCoins;
  int score = 0;
  int hintLetters = Config.startHintLetters;
  int hintWords = Config.startHintWords;
  bool soundOn = true;
  bool hapticsOn = true;
  int stagesCompletedCount = 0;
  String lastDaily = '';
  int dailyStreak = 0;
  final Map<String, List<int>> _medals = {};

  Future<void> load() async {
    final p = _p = await SharedPreferences.getInstance();
    coins = p.getInt('coins') ?? Config.startCoins;
    score = p.getInt('score') ?? 0;
    hintLetters = p.getInt('hintLetters') ?? Config.startHintLetters;
    hintWords = p.getInt('hintWords') ?? Config.startHintWords;
    soundOn = p.getBool('soundOn') ?? true;
    hapticsOn = p.getBool('hapticsOn') ?? true;
    stagesCompletedCount = p.getInt('stagesDone') ?? 0;
    lastDaily = p.getString('lastDaily') ?? '';
    dailyStreak = p.getInt('dailyStreak') ?? 0;
    _medals.clear();
    for (final k in p.getKeys().where((k) => k.startsWith('medals_'))) {
      final l = p.getStringList(k) ?? [];
      _medals[k.substring(7)] = l.map((e) => int.tryParse(e) ?? 0).toList();
    }
    SoundService.I.enabled = soundOn;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _p;
    if (p == null) return;
    await p.setInt('coins', coins);
    await p.setInt('score', score);
    await p.setInt('hintLetters', hintLetters);
    await p.setInt('hintWords', hintWords);
    await p.setBool('soundOn', soundOn);
    await p.setBool('hapticsOn', hapticsOn);
    await p.setInt('stagesDone', stagesCompletedCount);
    await p.setString('lastDaily', lastDaily);
    await p.setInt('dailyStreak', dailyStreak);
    for (final e in _medals.entries) {
      await p.setStringList('medals_${e.key}', e.value.map((x) => '$x').toList());
    }
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ----------------------------------------------------------- medals
  List<int> medalsFor(String iso, {int stages = 5}) {
    final l = _medals[iso] ?? [];
    return List.generate(stages, (i) => i < l.length ? l[i] : 0);
  }

  int medalAt(String iso, int stage) => medalsFor(iso)[stage];

  bool countryCompleted(String iso, int stages) =>
      medalsFor(iso, stages: stages).every((m) => m > 0);

  int get totalMedals =>
      _medals.values.fold(0, (a, l) => a + l.where((m) => m > 0).length);

  int get goldMedals =>
      _medals.values.fold(0, (a, l) => a + l.where((m) => m == 3).length);

  bool stageUnlocked(String iso, int stage) {
    if (Config.unlockAll || stage == 0) return true;
    return medalAt(iso, stage - 1) > 0;
  }

  /// ثبت پایان مرحله؛ فقط در صورت بهتر شدن مدال امتیاز و سکه می‌دهد
  ({int coins, int points}) completeStage(String iso, int stage, int medal,
      {int stageCount = 5}) {
    final list = medalsFor(iso, stages: stageCount);
    final old = list[stage];
    var gainCoins = 0, gainPoints = 0;
    if (medal > old) {
      gainCoins = Config.medalCoins[medal] - Config.medalCoins[old];
      gainPoints =
          (Config.medalPoints[medal] - Config.medalPoints[old]) * (stage + 1);
      list[stage] = medal;
      _medals[iso] = list;
      coins += gainCoins;
      score += gainPoints;
    }
    stagesCompletedCount++;
    _changed();
    return (coins: gainCoins, points: gainPoints);
  }

  // ------------------------------------------------------------ coins
  void addCoins(int n) {
    coins += n;
    _changed();
  }

  bool spendCoins(int n) {
    if (coins < n) return false;
    coins -= n;
    _changed();
    return true;
  }

  /// مصرف یک راهنمای حرف؛ اول از موجودی، بعد از سکه
  bool useHintLetter() {
    if (hintLetters > 0) {
      hintLetters--;
      _changed();
      return true;
    }
    return spendCoins(Config.hintLetterCost);
  }

  bool useHintWord() {
    if (hintWords > 0) {
      hintWords--;
      _changed();
      return true;
    }
    return spendCoins(Config.hintWordCost);
  }

  bool buyLetterPack() {
    if (!spendCoins(Config.packLettersCost)) return false;
    hintLetters += Config.packLettersCount;
    _changed();
    return true;
  }

  bool buyWordPack() {
    if (!spendCoins(Config.packWordsCost)) return false;
    hintWords += Config.packWordsCount;
    _changed();
    return true;
  }

  // ------------------------------------------------------------ daily
  String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  String _yesterday() {
    final n = DateTime.now().subtract(const Duration(days: 1));
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  bool get canClaimDaily => lastDaily != _today();

  /// روز بعدیِ جایزه (۰ تا ۶)
  int get nextDailyIndex {
    if (lastDaily == _yesterday()) return dailyStreak % Config.dailyRewards.length;
    return 0;
  }

  int claimDaily() {
    if (!canClaimDaily) return 0;
    final idx = nextDailyIndex;
    final reward = Config.dailyRewards[idx];
    dailyStreak = idx + 1;
    lastDaily = _today();
    coins += reward;
    _changed();
    return reward;
  }

  // --------------------------------------------------------- settings
  void setSound(bool v) {
    soundOn = v;
    SoundService.I.enabled = v;
    _changed();
  }

  void setHaptics(bool v) {
    hapticsOn = v;
    _changed();
  }

  void haptic([bool strong = false]) {
    if (!hapticsOn) return;
    strong ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
  }

  Future<void> resetProgress() async {
    final p = _p;
    if (p != null) await p.clear();
    coins = Config.startCoins;
    score = 0;
    hintLetters = Config.startHintLetters;
    hintWords = Config.startHintWords;
    stagesCompletedCount = 0;
    lastDaily = '';
    dailyStreak = 0;
    _medals.clear();
    await _save();
    notifyListeners();
  }
}
