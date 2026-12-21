import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../game/game_controller.dart';
import '../services/locator.dart';
import '../services/sound_service.dart';

/// دایره‌ی حروف: با کشیدن انگشت روی حروف، کلمه ساخته می‌شود
class LetterWheel extends StatefulWidget {
  final List<String> letters;
  final double size;
  final SubmitResult Function(String attempt) onSubmit;
  final VoidCallback onShuffle;

  const LetterWheel({
    super.key,
    required this.letters,
    required this.size,
    required this.onSubmit,
    required this.onShuffle,
  });

  @override
  State<LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<LetterWheel>
    with SingleTickerProviderStateMixin {
  final List<int> _path = [];
  Offset? _pointer;
  SubmitResult? _flash;
  late final AnimationController _shake =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 380));

  double get _nodeR => (widget.size * 0.105).clamp(20.0, 30.0).toDouble();
  double get _ringR => widget.size / 2 - _nodeR - 4;
  Offset get _center => Offset(widget.size / 2, widget.size / 2);

  Offset _pos(int i) {
    final n = widget.letters.length;
    final a = -pi / 2 + 2 * pi * i / n;
    return _center + Offset(cos(a), sin(a)) * _ringR;
  }

  int? _hit(Offset p) {
    for (var i = 0; i < widget.letters.length; i++) {
      if ((p - _pos(i)).distance <= _nodeR * 1.1) return i;
    }
    return null;
  }

  @override
  void didUpdateWidget(covariant LetterWheel old) {
    super.didUpdateWidget(old);
    if (old.letters != widget.letters) {
      _path.clear();
      _pointer = null;
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _down(PointerEvent e) {
    final h = _hit(e.localPosition);
    setState(() {
      _flash = null;
      _path.clear();
      _pointer = e.localPosition;
      if (h != null) {
        _path.add(h);
        SoundService.I.tick();
        app.haptic();
      }
    });
  }

  void _move(PointerEvent e) {
    if (_path.isEmpty) return;
    final h = _hit(e.localPosition);
    setState(() {
      _pointer = e.localPosition;
      if (h == null) return;
      if (_path.length >= 2 && h == _path[_path.length - 2]) {
        _path.removeLast();
        SoundService.I.tick();
      } else if (!_path.contains(h)) {
        _path.add(h);
        SoundService.I.tick();
        app.haptic();
      }
    });
  }

  void _up(PointerEvent e) {
    if (_path.length >= 2) {
      final attempt = _path.map((i) => widget.letters[i]).join();
      final res = widget.onSubmit(attempt);
      setState(() => _flash = res);
      if (res == SubmitResult.wrong || res == SubmitResult.already) {
        _shake.forward(from: 0);
        app.haptic(true);
      }
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _flash = null);
      });
    }
    setState(() {
      _path.clear();
      _pointer = null;
    });
  }

  Color _previewColor() {
    switch (_flash) {
      case SubmitResult.correct:
        return AppColors.good;
      case SubmitResult.wrong:
        return AppColors.bad;
      case SubmitResult.already:
        return AppColors.accentDark;
      default:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final preview = _path.map((i) => widget.letters[i]).join();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: AnimatedBuilder(
            animation: _shake,
            builder: (_, child) => Transform.translate(
              offset: Offset(sin(_shake.value * pi * 6) * 8 * (1 - _shake.value), 0),
              child: child,
            ),
            child: preview.isEmpty
                ? const SizedBox.shrink()
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    decoration: BoxDecoration(
                      color: _previewColor(),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(preview,
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _flash == null ? AppColors.ink : Colors.white)),
                  ),
          ),
        ),
        Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: (e) => setState(() {
            _path.clear();
            _pointer = null;
          }),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _LinePainter(
                    points: _path.map(_pos).toList(),
                    pointer: _pointer,
                  ),
                ),
              ),
              for (var i = 0; i < widget.letters.length; i++)
                Positioned(
                  left: _pos(i).dx - _nodeR,
                  top: _pos(i).dy - _nodeR,
                  child: _node(i),
                ),
              Positioned(
                left: size / 2 - 24,
                top: size / 2 - 24,
                child: Listener(
                  // دکمه‌ی به‌هم‌ریختن؛ رویدادش جدا از کشیدن است
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) {},
                  child: GestureDetector(
                    onTap: widget.onShuffle,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Colors.white24),
                      child: const Icon(Icons.shuffle_rounded,
                          color: Colors.white, size: 26),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _node(int i) {
    final on = _path.contains(i);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: _nodeR * 2,
      height: _nodeR * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? AppColors.accent : Colors.white,
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: Text(widget.letters[i],
          style: TextStyle(
              fontSize: _nodeR * 0.95,
              fontWeight: FontWeight.bold,
              color: AppColors.ink)),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<Offset> points;
  final Offset? pointer;
  _LinePainter({required this.points, required this.pointer});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final paint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.85)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    if (pointer != null) path.lineTo(pointer!.dx, pointer!.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}
