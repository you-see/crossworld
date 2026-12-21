import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/locator.dart';
import '../widgets/common.dart';
import 'game_screen.dart';

class StagesScreen extends StatelessWidget {
  final Country country;
  const StagesScreen({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final content = repo.content[country.iso3]!;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            ScreenBar(title: country.nameFa, actions: const [CoinChip()]),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (_, __) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    _header(content),
                    const SizedBox(height: 12),
                    for (var i = 0; i < content.stages.length; i++)
                      _stageTile(context, content, i),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _header(CountryContent content) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        Container(
          width: 112,
          height: 112,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: AppColors.bgTop, borderRadius: BorderRadius.circular(18)),
          child: MapImage(country, size: 96),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(country.nameEn,
                style: const TextStyle(color: Colors.black45, fontSize: 12)),
            const SizedBox(height: 4),
            _info(Icons.location_city, 'پایتخت', country.capitalFa),
            _info(Icons.payments_outlined, 'واحد پول', country.currencyFa),
            _info(Icons.schedule, 'منطقه‌ی زمانی', country.timeZone),
          ]),
        ),
      ]),
    );
  }

  Widget _info(IconData i, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Icon(i, size: 16, color: AppColors.accentDark),
          const SizedBox(width: 6),
          Text('$k: ', style: const TextStyle(fontSize: 12, color: Colors.black54)),
          Expanded(
              child: Text(v,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold))),
        ]),
      );

  Widget _stageTile(BuildContext context, CountryContent content, int i) {
    final stage = content.stages[i];
    final unlocked = app.stageUnlocked(country.iso3, i);
    final medal = app.medalAt(country.iso3, i);
    final diff = Config.stageDifficulty[i.clamp(0, Config.stageDifficulty.length - 1)];
    return Opacity(
      opacity: unlocked ? 1 : 0.55,
      child: Card(
        color: AppColors.card,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: unlocked ? AppColors.accent : AppColors.locked,
            child: unlocked
                ? Text(fa(i + 1),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.ink))
                : const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
          ),
          title: Text(stage.name.isEmpty ? 'مرحله‌ی ${fa(i + 1)}' : stage.name,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('$diff  •  ${fa(stage.words.length)} کلمه',
              style: const TextStyle(fontSize: 12)),
          trailing: MedalIcon(medal, size: 34),
          onTap: () {
            if (!unlocked) {
              toast(context, 'اول مرحله‌ی قبل را حل کنید');
              return;
            }
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => GameScreen(country: country, stageIndex: i)));
          },
        ),
      ),
    );
  }
}
