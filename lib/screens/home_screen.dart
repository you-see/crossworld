import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/ad_service.dart';
import '../services/locator.dart';
import '../services/sound_service.dart';
import '../widgets/common.dart';
import 'countries_screen.dart';
import 'passport_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && app.canClaimDaily) _showDaily();
    });
  }

  Future<void> _showDaily() async {
    final idx = app.nextDailyIndex;
    final got = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('جایزه‌ی روزانه', textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < Config.dailyRewards.length; i++)
                Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: i == idx
                        ? AppColors.accent
                        : (i < idx ? Colors.green.shade100 : Colors.black12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(children: [
                    Text('روز ${fa(i + 1)}', style: const TextStyle(fontSize: 10)),
                    Icon(i < idx ? Icons.check_circle : Icons.monetization_on,
                        size: 20, color: AppColors.ink),
                    Text(fa(Config.dailyRewards[i]),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('هر روز سر بزنید تا جایزه‌ها بزرگ‌تر شوند.',
              style: TextStyle(fontSize: 12)),
        ]),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accentDark),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('دریافت ${fa(Config.dailyRewards[idx])} سکه'),
          ),
        ],
      ),
    );
    if (got == true) {
      app.claimDaily();
      SoundService.I.coin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                CoinChip(onTap: () => _go(const ShopScreen())),
                const SizedBox(width: 8),
                const ScoreChip(),
                const Spacer(),
                ListenableBuilder(
                  listenable: app,
                  builder: (_, __) => Stack(clipBehavior: Clip.none, children: [
                    RoundButton(
                        icon: Icons.card_giftcard_rounded,
                        onTap: () {
                          if (app.canClaimDaily) {
                            _showDaily();
                          } else {
                            toast(context, 'جایزه‌ی امروز را گرفته‌اید؛ فردا دوباره بیایید');
                          }
                        }),
                    if (app.canClaimDaily)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                                color: AppColors.bad, shape: BoxShape.circle)),
                      ),
                  ]),
                ),
              ]),
            ),
            const Spacer(),
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.accent),
              child: const Icon(Icons.public, size: 76, color: AppColors.ink),
            ),
            const SizedBox(height: 14),
            const Text('کراس‌ورلد',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold)),
            const Text('کشورها را کشف کن، کلمه‌ها را پیدا کن',
                style: TextStyle(color: Colors.white70)),
            const Spacer(),
            SizedBox(
              width: 240,
              height: 60,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.ink,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () => _go(const CountriesScreen()),
                icon: const Icon(Icons.play_arrow_rounded, size: 32),
                label: const Text('شروع بازی',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _menu(Icons.storefront_rounded, 'فروشگاه', const ShopScreen()),
              _menu(Icons.menu_book_rounded, 'گذرنامه', const PassportScreen()),
              _menu(Icons.settings_rounded, 'تنظیمات', const SettingsScreen()),
            ]),
            const Spacer(),
            const BannerSlot(AdPlacement.homeBanner),
          ]),
        ),
      ),
    );
  }

  Widget _menu(IconData icon, String label, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(children: [
        RoundButton(icon: icon, onTap: () => _go(page)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }

  void _go(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}
