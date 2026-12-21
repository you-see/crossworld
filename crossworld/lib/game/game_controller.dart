import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/config.dart';
import '../models/models.dart';
import '../services/sound_service.dart';

enum SubmitResult { correct, wrong, already, ignored }

/// منطق یک مرحله‌ی در حال بازی
class GameController extends ChangeNotifier {
  final Stage stage;
  final int stageIndex;
  final Random _rng = Random();

  final Map<int, String> filled = {};
  final Set<int> solved = {};
  final Map<int, List<int>> cellWords = {}; // خانه -> اندیس کلمه‌ها
  int? selected;
  int hintsUsed = 0;
  int mistakes = 0;
  bool completed = false;
  List<String> wheel = [];

  static const _pool = 'ابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی';

  GameController(this.stage, this.stageIndex) {
    for (var i = 0; i < stage.words.length; i++) {
      for (final k in stage.words[i].cellKeys) {
        cellWords.putIfAbsent(k, () => []).add(i);
      }
    }
    _selectFirstUnsolved();
  }

  bool isWhite(int r, int c) => cellWords.containsKey(cellKey(r, c));

  WordEntry? get selectedWord => selected == null ? null : stage.words[selected!];

  Set<int> get selectedCells =>
      selectedWord == null ? <int>{} : selectedWord!.cellKeys.toSet();

  /// خانه‌ی کانونی: اولین خانه‌ی خالی کلمه‌ی انتخاب‌شده
  int? get focusCell {
    final w = selectedWord;
    if (w == null) return null;
    for (final k in w.cellKeys) {
      if (!filled.containsKey(k)) return k;
    }
    return null;
  }

  int get solvedCount => solved.length;

  // ---------------------------------------------------------- selection
  void selectCell(int r, int c) {
    final ws = cellWords[cellKey(r, c)];
    if (ws == null) return;
    final open = ws.where((i) => !solved.contains(i)).toList();
    if (open.isEmpty) return;
    int pick = open.first;
    if (selected != null && open.contains(selected) && open.length > 1) {
      pick = open.firstWhere((i) => i != selected);
    }
    _select(pick);
  }

  void _select(int i) {
    selected = i;
    _buildWheel();
    notifyListeners();
  }

  void _selectFirstUnsolved() {
    for (var i = 0; i < stage.words.length; i++) {
      if (!solved.contains(i)) {
        selected = i;
        _buildWheel();
        return;
      }
    }
    selected = null;
    wheel = [];
  }

  // -------------------------------------------------------------- wheel
  void _buildWheel() {
    final w = selectedWord;
    if (w == null) {
      wheel = [];
      return;
    }
    final letters = w.word.split('');
    final want = Config.decoysPerStage[min(stageIndex, Config.decoysPerStage.length - 1)];
    final decoyCount = max(0, min(want, Config.maxWheelLetters - letters.length));
    final candidates = _pool.split('').where((ch) => !letters.contains(ch)).toList()
      ..shuffle(_rng);
    final all = [...letters, ...candidates.take(decoyCount)];
    _shuffleDifferent(all, w.word);
    wheel = all;
  }

  void _shuffleDifferent(List<String> l, String avoid) {
    for (var t = 0; t < 10; t++) {
      l.shuffle(_rng);
      if (l.join() != avoid || l.length < 3) return;
    }
  }

  void shuffleWheel() {
    final l = [...wheel];
    for (var t = 0; t < 10; t++) {
      l.shuffle(_rng);
      if (l.join() != wheel.join()) break;
    }
    wheel = l;
    notifyListeners();
  }

  // ------------------------------------------------------------- submit
  SubmitResult submit(String attempt) {
    attempt = normalizeFa(attempt);
    if (attempt.length < 2 || completed) return SubmitResult.ignored;
    for (var i = 0; i < stage.words.length; i++) {
      if (!solved.contains(i) && stage.words[i].word == attempt) {
        _fillWord(i);
        _afterFill();
        return SubmitResult.correct;
      }
    }
    for (var i = 0; i < stage.words.length; i++) {
      if (solved.contains(i) && stage.words[i].word == attempt) {
        return SubmitResult.already;
      }
    }
    mistakes++;
    notifyListeners();
    return SubmitResult.wrong;
  }

  void _fillWord(int i) {
    final w = stage.words[i];
    final keys = w.cellKeys;
    for (var j = 0; j < keys.length; j++) {
      filled[keys[j]] = w.word[j];
    }
  }

  /// بعد از هر پر شدن: کلمه‌هایی که کامل شده‌اند حل‌شده حساب می‌شوند
  void _afterFill() {
    for (var i = 0; i < stage.words.length; i++) {
      if (solved.contains(i)) continue;
      final keys = stage.words[i].cellKeys;
      if (keys.every(filled.containsKey)) solved.add(i);
    }
    if (solved.length == stage.words.length) {
      completed = true;
      selected = null;
      wheel = [];
    } else if (selected == null || solved.contains(selected)) {
      _selectFirstUnsolved();
    }
    notifyListeners();
  }

  // -------------------------------------------------------------- hints
  /// حرف بعدیِ کلمه‌ی انتخاب‌شده را آشکار می‌کند
  bool revealLetter() {
    final w = selectedWord;
    if (w == null) return false;
    final keys = w.cellKeys;
    for (var j = 0; j < keys.length; j++) {
      if (!filled.containsKey(keys[j])) {
        filled[keys[j]] = w.word[j];
        hintsUsed++;
        _afterFill();
        return true;
      }
    }
    return false;
  }

  bool revealWord() {
    final i = selected;
    if (i == null) return false;
    _fillWord(i);
    hintsUsed += 2;
    _afterFill();
    return true;
  }

  // -------------------------------------------------------------- medal
  /// ۳ طلا، ۲ نقره، ۱ برنز
  int get medal {
    if (hintsUsed == 0 && mistakes <= 2) return 3;
    if (hintsUsed <= 2 && mistakes <= 6) return 2;
    return 1;
  }

  void playWinSound() => SoundService.I.win();
}
