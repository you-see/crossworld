import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/config.dart';
import '../models/models.dart';
import '../services/ad_service.dart';
import '../services/locator.dart';
import '../widgets/common.dart';
import 'stages_screen.dart';

class CountriesScreen extends StatefulWidget {
  const CountriesScreen({super.key});

  @override
  State<CountriesScreen> createState() => _CountriesScreenState();
}

class _CountriesScreenState extends State<CountriesScreen> {
  String _q = '';

  bool _unlocked(Country c) {
    if (Config.unlockAll) return true;
    final p = repo.playable;
    final i = p.indexWhere((x) => x.iso3 == c.iso3);
    if (i <= 0) return i == 0;
    final prev = p[i - 1];
    return app.countryCompleted(prev.iso3, repo.content[prev.iso3]!.stages.length);
  }

  @override
  Widget build(BuildContext context) {
    final list = repo.ordered.where((c) {
      if (_q.isEmpty) return true;
      final q = normalizeFa(_q).toLowerCase();
      return normalizeFa(c.nameFa).contains(q) ||
          c.nameEn.toLowerCase().contains(q) ||
          normalizeFa(c.capitalFa).contains(q);
    }).toList();

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenBar(title: 'انتخاب کشور', actions: [CoinChip()]),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: 'جست‌وجوی کشور یا پایتخت...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (_, __) => ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _tile(list[i]),
                ),
              ),
            ),
            const BannerSlot(AdPlacement.countriesBanner),
          ]),
        ),
      ),
    );
  }

  Widget _tile(Country c) {
    final has = repo.hasLevels(c);
    final unlocked = has && _unlocked(c);
    final stages = has ? repo.content[c.iso3]!.stages.length : 5;
    final medals = app.medalsFor(c.iso3, stages: stages);
    final done = medals.where((m) => m > 0).length;
    return Opacity(
      opacity: unlocked ? 1 : 0.6,
      child: Card(
        color: AppColors.card,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (!has) {
              toast(context, 'مرحله‌های ${c.nameFa} به‌زودی اضافه می‌شود');
            } else if (!unlocked) {
              toast(context, 'اول همه‌ی مرحله‌های کشور قبلی را حل کنید');
            } else {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => StagesScreen(country: c)));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                    color: AppColors.bgTop,
                    borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.all(6),
                child: MapImage(c, size: 52, grey: !unlocked),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.nameFa,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      Text('پایتخت: ${c.capitalFa}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black54)),
                      const SizedBox(height: 4),
                      if (has)
                        Row(children: [
                          for (final m in medals) MedalIcon(m, size: 20),
                        ])
                      else
                        const Text('به‌زودی',
                            style: TextStyle(fontSize: 12, color: Colors.black45)),
                    ]),
              ),
              if (has && unlocked)
                Text('${fa(done)}/${fa(stages)}',
                    style: const TextStyle(fontWeight: FontWeight.bold))
              else
                const Icon(Icons.lock_rounded, color: AppColors.locked),
            ]),
          ),
        ),
      ),
    );
  }
}
