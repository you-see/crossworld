import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/locator.dart';

class CoinChip extends StatelessWidget {
  final VoidCallback? onTap;
  const CoinChip({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (_, __) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.6)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.monetization_on, color: AppColors.accent, size: 20),
            const SizedBox(width: 6),
            Text(fa(app.coins),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    );
  }
}

class ScoreChip extends StatelessWidget {
  const ScoreChip({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 20),
          const SizedBox(width: 6),
          Text(fa(app.score),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

class MedalIcon extends StatelessWidget {
  final int medal; // 0..3
  final double size;
  const MedalIcon(this.medal, {super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Icon(
      medal == 0 ? Icons.workspace_premium_outlined : Icons.workspace_premium,
      color: AppColors.medal(medal),
      size: size,
    );
  }
}

/// نقشه‌ی کشور؛ اگر فایل نبود آیکن جایگزین نشان می‌دهد
class MapImage extends StatelessWidget {
  final Country country;
  final double size;
  final bool grey;
  const MapImage(this.country, {super.key, this.size = 56, this.grey = false});

  @override
  Widget build(BuildContext context) {
    final path = country.mapAsset;
    Widget child = path == null
        ? Icon(Icons.public, size: size * 0.7, color: Colors.white54)
        : Image.asset(path,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.public, size: size * 0.7, color: Colors.white54));
    if (grey) {
      child = ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.modulate),
        child: child,
      );
    }
    return SizedBox(width: size, height: size, child: child);
  }
}

class RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const RoundButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black26,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

/// نوار بالای صفحه‌های داخلی
class ScreenBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const ScreenBar({super.key, required this.title, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(children: [
        RoundButton(
            icon: Icons.arrow_forward_rounded,
            onTap: () => Navigator.maybePop(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ),
        ...actions,
      ]),
    );
  }
}

void toast(BuildContext context, String msg) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(msg, textAlign: TextAlign.center),
    behavior: SnackBarBehavior.floating,
    duration: const Duration(milliseconds: 1600),
  ));
}
