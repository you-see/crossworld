import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';

/// نام جایگاه‌های تبلیغ؛ برای هر جایگاه می‌شود شناسه‌ی واحد تبلیغ جدا گذاشت.
class AdPlacement {
  static const homeBanner = 'home_banner';
  static const countriesBanner = 'countries_banner';
  static const gameBanner = 'game_banner';
  static const shopRewarded = 'shop_rewarded';
  static const hintRewarded = 'hint_rewarded';
  static const stageEndInterstitial = 'stage_end_interstitial';
}

/// رابط یکتای تبلیغات. بقیه‌ی برنامه فقط با همین رابط کار می‌کند.
/// برای وصل کردن شبکه‌ی واقعی (AdMob، تپسل، یکتانت، ...):
///   1) یک کلاس جدید بنویسید که AdService را پیاده کند،
///   2) در main.dart مقدار `adService` را با آن عوض کنید.
/// هیچ جای دیگری از برنامه نیاز به تغییر ندارد.
abstract class AdService {
  Future<void> init();

  /// بنر؛ اگر تبلیغی نیست باید SizedBox.shrink برگرداند.
  Widget banner(BuildContext context, String placement);

  /// تبلیغ تشویقی. true یعنی کاربر کامل دید و باید جایزه بگیرد.
  Future<bool> showRewarded(BuildContext context, String placement);

  /// تبلیغ تمام‌صفحه (در لحظه‌های طبیعی مثل پایان مرحله)
  Future<void> showInterstitial(BuildContext context, String placement);

  /// اگر بعداً «حذف تبلیغات» فروخته شد، این را true کنید.
  bool get adsRemoved;
}

/// پیاده‌سازی موقت: فقط محل تبلیغ را نشان می‌دهد و تبلیغ تشویقی را شبیه‌سازی می‌کند.
class PlaceholderAdService implements AdService {
  int _stageCounter = 0;

  @override
  bool adsRemoved = false;

  @override
  Future<void> init() async {}

  @override
  Widget banner(BuildContext context, String placement) {
    if (adsRemoved || !Config.showAdPlaceholders) return const SizedBox.shrink();
    return Container(
      height: 50,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: const Text('محل نمایش تبلیغ بنری',
          style: TextStyle(color: Colors.white60, fontSize: 12)),
    );
  }

  @override
  Future<bool> showRewarded(BuildContext context, String placement) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('تبلیغ تشویقی (نمونه)'),
        content: const Text(
            'اینجا تبلیغ ویدیویی نمایش داده می‌شود.\nبعد از دیدن کامل تبلیغ، جایزه داده می‌شود.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('بستن')),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accentDark),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('دیدن تا آخر')),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Future<void> showInterstitial(BuildContext context, String placement) async {
    if (adsRemoved) return;
    _stageCounter++;
    if (_stageCounter % Config.interstitialEveryNStages != 0) return;
    // اینجا تبلیغ تمام‌صفحه‌ی واقعی را نمایش دهید.
  }
}

/// نمونه‌ی مشترک؛ در main.dart می‌توان عوضش کرد.
AdService adService = PlaceholderAdService();

/// ویجت آماده‌ی بنر برای قرار دادن در هر صفحه
class BannerSlot extends StatelessWidget {
  final String placement;
  const BannerSlot(this.placement, {super.key});

  @override
  Widget build(BuildContext context) => adService.banner(context, placement);
}
