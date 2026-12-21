import 'dart:math';
import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../game/game_controller.dart';
import '../models/models.dart';
import '../services/ad_service.dart';
import '../services/locator.dart';
import '../services/sound_service.dart';
import '../widgets/common.dart';
import '../widgets/crossword_grid.dart';
import '../widgets/letter_wheel.dart';
import 'shop_screen.dart';

class GameScreen extends StatefulWidget {
  final Country country;
  final int stageIndex;
  const GameScreen({super.key, required this.country, required this.stageIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final CountryContent _content = repo.content[widget.country.iso3]!;
  late final Stage _stage = _content.stages[widget.stageIndex];
  late final GameController ctrl = GameController(_stage, widget.stageIndex);
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    ctrl.addListener(_onChange);
  }

  @override
  void dispose() {
    ctrl.removeListener(_onChange);
    ctrl.dispose();
    super.dispose();
  }

  void _onChange() {
    if (ctrl.completed && !_finishing) {
      _finishing = true;
      _finish();
    }
  }

  // -------------------------------------------------------------- actions
  SubmitResult _submit(String attempt) {
    final r = ctrl.submit(attempt);
    switch (r) {
      case SubmitResult.correct:
        if (!ctrl.completed) SoundService.I.success();
        app.haptic(true);
      case SubmitResult.wrong:
        SoundService.I.error();
      case SubmitResult.already:
        toast(context, 'این کلمه را قبلاً پیدا کرده‌اید');
      case SubmitResult.ignored:
        break;
    }
    return r;
  }

  Future<void> _hintLetter() async {
    if (ctrl.selected == null || ctrl.completed) return;
    if (!app.useHintLetter()) return _noCoins();
    SoundService.I.tick();
    ctrl.revealLetter();
  }

  Future<void> _hintWord() async {
    if (ctrl.selected == null || ctrl.completed) return;
    if (!app.useHintWord()) return _noCoins();
    SoundService.I.success();
    ctrl.revealWord();
  }

  Future<void> _watchAd() async {
    final ok = await adService.showRewarded(context, AdPlacement.hintRewarded);
    if (ok) {
      app.addCoins(Config.rewardedAdCoins);
      SoundService.I.coin();
      if (mounted) toast(context, '${fa(Config.rewardedAdCoins)} سکه گرفتید');
    }
  }

  Future<void> _noCoins() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سکه کافی نیست', textAlign: TextAlign.center),
        content: const Text('با دیدن یک تبلیغ کوتاه سکه بگیرید یا به فروشگاه بروید.',
            textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accentDark),
            onPressed: () {
              Navigator.pop(ctx);
              _watchAd();
            },
            child: Text('تبلیغ  +${fa(Config.rewardedAdCoins)} سکه'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ShopScreen()));
            },
            child: const Text('فروشگاه'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- finish
  String _tidbit() {
    final c = widget.country;
    if (widget.stageIndex == _content.stages.length - 1 &&
        _content.funFact.isNotEmpty) {
      return _content.funFact;
    }
    switch (widget.stageIndex % 3) {
      case 0:
        return 'پایتخت ${c.nameFa} شهر ${c.capitalFa} است.';
      case 1:
        return 'واحد پول ${c.nameFa} «${c.currencyFa}» (${c.currencyCode}) است.';
      default:
        return 'منطقه‌ی زمانی ${c.nameFa}: ${c.timeZone}';
    }
  }

  Future<void> _finish() async {
    SoundService.I.win();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final medal = ctrl.medal;
    final gain = app.completeStage(widget.country.iso3, widget.stageIndex, medal,
        stageCount: _content.stages.length);
    final hasNext = widget.stageIndex + 1 < _content.stages.length;
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _WinDialog(
        medal: medal,
        coins: gain.coins,
        points: gain.points,
        tidbit: _tidbit(),
        hasNext: hasNext,
        countryDone: !hasNext,
      ),
    );
    if (!mounted) return;
    await adService.showInterstitial(context, AdPlacement.stageEndInterstitial);
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (action == 'next' && hasNext) {
      nav.pushReplacement(MaterialPageRoute(
          builder: (_) => GameScreen(
              country: widget.country, stageIndex: widget.stageIndex + 1)));
    } else if (action == 'replay') {
      nav.pushReplacement(MaterialPageRoute(
          builder: (_) => GameScreen(
              country: widget.country, stageIndex: widget.stageIndex)));
    } else {
      nav.pop();
    }
  }

  Future<bool> _confirmExit() async {
    if (ctrl.completed || ctrl.solvedCount == 0) return true;
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خروج از مرحله؟'),
        content: const Text('پیشرفت این مرحله ذخیره نمی‌شود.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ادامه‌ی بازی')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('خروج')),
        ],
      ),
    );
    return r ?? false;
  }

  // ---------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmExit()) nav.pop();
      },
      child: Scaffold(
        body: AppBackground(
          child: SafeArea(
            child: LayoutBuilder(builder: (context, cons) {
              final wheel =
                  min(cons.maxWidth * 0.70, cons.maxHeight * 0.26).clamp(170.0, 280.0).toDouble();
              return Column(children: [
                _topBar(),
                _clueCard(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: ListenableBuilder(
                      listenable: ctrl,
                      builder: (_, __) => CrosswordGrid(ctrl: ctrl),
                    ),
                  ),
                ),
                _hintRow(),
                ListenableBuilder(
                  listenable: ctrl,
                  builder: (_, __) => LetterWheel(
                    letters: ctrl.wheel,
                    size: wheel,
                    onSubmit: _submit,
                    onShuffle: ctrl.shuffleWheel,
                  ),
                ),
                const SizedBox(height: 6),
                const BannerSlot(AdPlacement.gameBanner),
              ]);
            }),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Row(children: [
        RoundButton(
            icon: Icons.arrow_forward_rounded,
            onTap: () async {
              final nav = Navigator.of(context);
              if (await _confirmExit()) nav.pop();
            }),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.country.nameFa,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            Text(
                'مرحله‌ی ${fa(widget.stageIndex + 1)} از ${fa(_content.stages.length)}'
                '${_stage.name.isEmpty ? '' : '  •  ${_stage.name}'}',
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ]),
        ),
        CoinChip(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ShopScreen()))),
      ]),
    );
  }

  Widget _clueCard() {
    return ListenableBuilder(
      listenable: ctrl,
      builder: (_, __) {
        final w = ctrl.selectedWord;
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
              color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: w == null
              ? const Center(
                  child: Text('آفرین! همه‌ی کلمه‌ها پیدا شد 🎉',
                      style: TextStyle(fontWeight: FontWeight.bold)))
              : Row(children: [
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(w.horizontal ? Icons.swap_horiz : Icons.swap_vert,
                        color: AppColors.accentDark),
                    Text('${fa(w.length)} حرفی',
                        style: const TextStyle(fontSize: 11)),
                  ]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(w.clue.isEmpty ? '—' : w.clue,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  Text('${fa(ctrl.solvedCount)}/${fa(_stage.words.length)}',
                      style: const TextStyle(color: Colors.black54, fontSize: 12)),
                ]),
        );
      },
    );
  }

  Widget _hintRow() {
    return ListenableBuilder(
      listenable: Listenable.merge([app, ctrl]),
      builder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          Expanded(
            child: _hintBtn(
              Icons.lightbulb_outline,
              'حرف',
              app.hintLetters > 0 ? '×${fa(app.hintLetters)}' : fa(Config.hintLetterCost),
              app.hintLetters == 0,
              _hintLetter,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _hintBtn(
              Icons.auto_fix_high,
              'کلمه',
              app.hintWords > 0 ? '×${fa(app.hintWords)}' : fa(Config.hintWordCost),
              app.hintWords == 0,
              _hintWord,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _hintBtn(Icons.ondemand_video, 'سکه‌ی رایگان',
                '+${fa(Config.rewardedAdCoins)}', true, _watchAd),
          ),
        ]),
      ),
    );
  }

  Widget _hintBtn(IconData icon, String label, String badge, bool coin,
      VoidCallback onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 22),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
              const SizedBox(width: 4),
              Text(badge,
                  style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
              if (coin && badge[0] != '+')
                const Icon(Icons.monetization_on, color: AppColors.accent, size: 12),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _WinDialog extends StatelessWidget {
  final int medal, coins, points;
  final String tidbit;
  final bool hasNext, countryDone;
  const _WinDialog({
    required this.medal,
    required this.coins,
    required this.points,
    required this.tidbit,
    required this.hasNext,
    required this.countryDone,
  });

  static const _names = ['', 'مدال برنز', 'مدال نقره', 'مدال طلا'];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.2, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Icon(Icons.workspace_premium,
              size: 100, color: AppColors.medal(medal)),
        ),
        Text(countryDone ? 'کشور کامل شد!' : 'مرحله تمام شد!',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(_names[medal], style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 10),
        if (coins > 0 || points > 0)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.monetization_on, color: AppColors.accentDark),
            Text(' +${fa(coins)}   '),
            const Icon(Icons.star_rounded, color: AppColors.accentDark),
            Text(' +${fa(points)}'),
          ])
        else
          const Text('برای پاداش بیشتر، با مدال بهتر دوباره بازی کنید',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.tips_and_updates, size: 18, color: AppColors.accentDark),
            const SizedBox(width: 8),
            Expanded(child: Text(tidbit, style: const TextStyle(fontSize: 12))),
          ]),
        ),
      ]),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowButtonSpacing: 4,
      actions: [
        if (hasNext)
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accentDark),
            onPressed: () => Navigator.pop(context, 'next'),
            child: const Text('مرحله‌ی بعد'),
          ),
        TextButton(
            onPressed: () => Navigator.pop(context, 'replay'),
            child: const Text('بازی دوباره')),
        TextButton(
            onPressed: () => Navigator.pop(context, 'back'),
            child: const Text('بازگشت')),
      ],
    );
  }
}
