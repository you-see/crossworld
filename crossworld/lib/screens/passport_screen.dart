import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/locator.dart';
import '../widgets/common.dart';

/// گذرنامه: برای هر کشور کامل‌شده یک مهر
class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = repo.playable;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenBar(title: 'گذرنامه'),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (_, __) {
                  final done = list
                      .where((c) => app.countryCompleted(
                          c.iso3, repo.content[c.iso3]!.stages.length))
                      .length;
                  return Column(children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18)),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _stat('مهر', '${fa(done)}/${fa(repo.countries.length)}'),
                            _stat('مدال', fa(app.totalMedals)),
                            _stat('طلا', fa(app.goldMedals)),
                            _stat('امتیاز', fa(app.score)),
                          ]),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                        itemCount: list.length,
                        itemBuilder: (_, i) => _stamp(list[i]),
                      ),
                    ),
                  ]);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _stat(String k, String v) => Column(children: [
        Text(v,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(k, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ]);

  Widget _stamp(Country c) {
    final n = repo.content[c.iso3]!.stages.length;
    final medals = app.medalsFor(c.iso3, stages: n);
    final complete = medals.every((m) => m > 0);
    final best = medals.reduce((a, b) => a < b ? a : b);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: complete ? AppColors.card : Colors.white12,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: complete ? AppColors.medal(best) : Colors.white24, width: 2),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: AppColors.bgTop, borderRadius: BorderRadius.circular(12)),
            child: MapImage(c, size: 70, grey: !complete),
          ),
        ),
        const SizedBox(height: 6),
        Text(c.nameFa,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: complete ? AppColors.ink : Colors.white70)),
        if (complete) MedalIcon(best, size: 20),
      ]),
    );
  }
}
