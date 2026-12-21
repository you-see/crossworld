import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/ad_service.dart';
import '../services/locator.dart';
import '../services/sound_service.dart';
import '../widgets/common.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenBar(title: 'فروشگاه', actions: [CoinChip()]),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    _section('سکه‌ی رایگان'),
                    _item(
                      context,
                      icon: Icons.ondemand_video,
                      title: 'تماشای تبلیغ',
                      subtitle: '${fa(Config.rewardedAdCoins)} سکه برای هر بار',
                      button: 'دریافت',
                      onTap: () async {
                        final ok = await adService.showRewarded(
                            context, AdPlacement.shopRewarded);
                        if (ok) {
                          app.addCoins(Config.rewardedAdCoins);
                          SoundService.I.coin();
                          if (context.mounted) {
                            toast(context, '${fa(Config.rewardedAdCoins)} سکه گرفتید');
                          }
                        }
                      },
                    ),
                    _item(
                      context,
                      icon: Icons.card_giftcard_rounded,
                      title: 'جایزه‌ی روزانه',
                      subtitle: app.canClaimDaily
                          ? '${fa(Config.dailyRewards[app.nextDailyIndex])} سکه آماده است'
                          : 'امروز دریافت شد',
                      button: 'دریافت',
                      enabled: app.canClaimDaily,
                      onTap: () {
                        final r = app.claimDaily();
                        SoundService.I.coin();
                        toast(context, '${fa(r)} سکه گرفتید');
                      },
                    ),
                    _section('بسته‌های راهنما (با سکه)'),
                    _item(
                      context,
                      icon: Icons.lightbulb_outline,
                      title: '${fa(Config.packLettersCount)} راهنمای حرف',
                      subtitle: 'موجودی شما: ${fa(app.hintLetters)}',
                      button: '${fa(Config.packLettersCost)} سکه',
                      onTap: () {
                        if (app.buyLetterPack()) {
                          SoundService.I.coin();
                          toast(context, 'خرید انجام شد');
                        } else {
                          toast(context, 'سکه کافی نیست');
                        }
                      },
                    ),
                    _item(
                      context,
                      icon: Icons.auto_fix_high,
                      title: '${fa(Config.packWordsCount)} راهنمای کلمه',
                      subtitle: 'موجودی شما: ${fa(app.hintWords)}',
                      button: '${fa(Config.packWordsCost)} سکه',
                      onTap: () {
                        if (app.buyWordPack()) {
                          SoundService.I.coin();
                          toast(context, 'خرید انجام شد');
                        } else {
                          toast(context, 'سکه کافی نیست');
                        }
                      },
                    ),
                    _section('خرید درون‌برنامه‌ای'),
                    // اینجا بعداً بسته‌های سکه‌ی پولی و «حذف تبلیغات» وصل می‌شود.
                    // برای حذف تبلیغات: adService.adsRemoved = true
                    _item(
                      context,
                      icon: Icons.monetization_on,
                      title: 'بسته‌های سکه',
                      subtitle: 'به‌زودی',
                      button: 'به‌زودی',
                      enabled: false,
                      onTap: () {},
                    ),
                    _item(
                      context,
                      icon: Icons.block,
                      title: 'حذف تبلیغات',
                      subtitle: 'به‌زودی',
                      button: 'به‌زودی',
                      enabled: false,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
      );

  Widget _item(BuildContext context,
      {required IconData icon,
      required String title,
      required String subtitle,
      required String button,
      required VoidCallback onTap,
      bool enabled = true}) {
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: AppColors.accent,
              child: Icon(icon, color: AppColors.ink)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accentDark),
            onPressed: enabled ? onTap : null,
            child: Text(button),
          ),
        ]),
      ),
    );
  }
}
