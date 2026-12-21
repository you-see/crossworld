import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/ad_service.dart';
import '../services/locator.dart';
import 'home_screen.dart';

/// اسپلش + لودینگ: بارگذاری داده‌ها، ذخیره‌ها و تبلیغات
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();
  double _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    setState(() => _error = null);
    try {
      final started = DateTime.now();
      await repo.load();
      setState(() => _progress = 0.45);
      await app.load();
      setState(() => _progress = 0.75);
      await adService.init();
      setState(() => _progress = 1);
      final spent = DateTime.now().difference(started);
      const minShow = Duration(milliseconds: 2200);
      if (spent < minShow) await Future.delayed(minShow - spent);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ));
    } catch (e) {
      if (mounted) setState(() => _error = 'خطا در بارگذاری: $e');
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: CurvedAnimation(parent: _anim, curve: Curves.elasticOut),
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accent,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 24)
                      ],
                    ),
                    child: const Icon(Icons.public, size: 80, color: AppColors.ink),
                  ),
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: _anim,
                  child: const Text('کراس‌ورلد',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 6),
                const Text('جدول‌های متقاطع دور دنیا',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 40),
                if (_error == null)
                  SizedBox(
                    width: 200,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress == 0 ? null : _progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        color: AppColors.accent,
                      ),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _boot, child: const Text('تلاش دوباره')),
                ],
                const SizedBox(height: 10),
                if (_error == null)
                  const Text('در حال آماده‌سازی...',
                      style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
