import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/locator.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            const ScreenBar(title: 'تنظیمات'),
            Expanded(
              child: ListenableBuilder(
                listenable: app,
                builder: (context, _) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: AppColors.card,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: Column(children: [
                        SwitchListTile(
                          title: const Text('صدا'),
                          secondary: const Icon(Icons.volume_up_rounded),
                          value: app.soundOn,
                          onChanged: app.setSound,
                        ),
                        SwitchListTile(
                          title: const Text('لرزش'),
                          secondary: const Icon(Icons.vibration),
                          value: app.hapticsOn,
                          onChanged: app.setHaptics,
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: AppColors.card,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: ListTile(
                        leading: const Icon(Icons.restart_alt, color: AppColors.bad),
                        title: const Text('پاک کردن پیشرفت'),
                        subtitle: const Text('همه‌ی مدال‌ها و سکه‌ها پاک می‌شود'),
                        onTap: () => _confirmReset(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text('کراس‌ورلد — نسخه‌ی ۱.۰.۰',
                          style: TextStyle(color: Colors.white54, fontSize: 12)),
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

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مطمئن هستید؟'),
        content: const Text('این کار قابل بازگشت نیست.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.bad),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('پاک شود')),
        ],
      ),
    );
    if (ok == true) {
      await app.resetProgress();
      if (context.mounted) toast(context, 'پیشرفت پاک شد');
    }
  }
}
