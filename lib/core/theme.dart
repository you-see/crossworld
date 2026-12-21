import 'package:flutter/material.dart';

class AppColors {
  static const bgTop = Color(0xFF0F2D4A);
  static const bgBottom = Color(0xFF1F7A8C);
  static const accent = Color(0xFFFFC857);
  static const accentDark = Color(0xFFE09F1F);
  static const ink = Color(0xFF1D2B3A);
  static const card = Color(0xFFFDF8EE);
  static const cell = Color(0xFFFFFFFF);
  static const cellSelectedWord = Color(0xFFFFE9A8);
  static const cellFocus = Color(0xFFFFC857);
  static const good = Color(0xFF3BB273);
  static const bad = Color(0xFFE15554);
  static const bronze = Color(0xFFCD7F32);
  static const silver = Color(0xFFB8C2CC);
  static const gold = Color(0xFFFFC300);
  static const locked = Color(0xFF8A97A5);

  static Color medal(int m) {
    switch (m) {
      case 1:
        return bronze;
      case 2:
        return silver;
      case 3:
        return gold;
      default:
        return locked;
    }
  }
}

const String kFont = 'Vazirmatn';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kFont,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.light,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: base.textTheme.apply(fontFamily: kFont),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

const _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// اعداد را فارسی می‌کند
String fa(Object n) {
  final s = n.toString();
  final b = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final d = int.tryParse(ch);
    b.write(d == null ? ch : _faDigits[d]);
  }
  return b.toString();
}

/// پس‌زمینه‌ی گرادیانی مشترک همه‌ی صفحه‌ها
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.bgTop, AppColors.bgBottom],
        ),
      ),
      child: child,
    );
  }
}
