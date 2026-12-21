import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
// import 'services/ad_service.dart';  // برای تعویض شبکه‌ی تبلیغاتی

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  // وقتی شبکه‌ی تبلیغاتی واقعی را نوشتید، اینجا جایگزین کنید:
  // adService = AdMobAdService();
  runApp(const CrossworldApp());
}

class CrossworldApp extends StatelessWidget {
  const CrossworldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'کراس‌ورلد',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const SplashScreen(),
    );
  }
}
