import 'package:audioplayers/audioplayers.dart';

/// جلوه‌های صوتی ساده؛ خطاهای صوتی هرگز بازی را خراب نمی‌کنند.
class SoundService {
  SoundService._();
  static final SoundService I = SoundService._();

  bool enabled = true;
  final Map<String, AudioPlayer> _players = {};

  Future<void> play(String name) async {
    if (!enabled) return;
    try {
      final p = _players.putIfAbsent(
        name,
        () => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency),
      );
      await p.stop();
      await p.play(AssetSource('sounds/$name.wav'));
    } catch (_) {}
  }

  void tick() => play('tick');
  void success() => play('success');
  void error() => play('error');
  void win() => play('win');
  void coin() => play('coin');
}
