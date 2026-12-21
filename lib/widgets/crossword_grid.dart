import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../game/game_controller.dart';
import '../models/models.dart';

/// جدول متقاطع؛ ستون ۰ سمت راست است (راست‌به‌چپ)
class CrosswordGrid extends StatelessWidget {
  final GameController ctrl;
  const CrosswordGrid({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final st = ctrl.stage;
    return LayoutBuilder(builder: (context, cons) {
      // اندازه‌ی هر «جایگاه» شامل حاشیه است تا جدول هرگز از کادر بیرون نزند
      final cell = min(cons.maxWidth / st.cols, cons.maxHeight / st.rows)
          .clamp(12.0, 56.0).toDouble();
      final sel = ctrl.selectedCells;
      final focus = ctrl.focusCell;
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var r = 0; r < st.rows; r++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var c = 0; c < st.cols; c++)
                      _cell(r, c, cell, sel, focus),
                  ],
                ),
            ],
          ),
        ),
        ),
      );
    });
  }

  Widget _cell(int r, int c, double size, Set<int> sel, int? focus) {
    if (!ctrl.isWhite(r, c)) return SizedBox(width: size, height: size);
    final k = cellKey(r, c);
    final letter = ctrl.filled[k];
    Color bg = AppColors.cell;
    if (sel.contains(k)) bg = AppColors.cellSelectedWord;
    if (focus == k) bg = AppColors.cellFocus;
    final pad = size > 24 ? 1.5 : 0.8;
    return GestureDetector(
      onTap: () => ctrl.selectCell(r, c),
      child: SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(pad),
          child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.16),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 2, offset: Offset(0, 1))
          ],
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, anim) =>
              ScaleTransition(scale: anim, child: child),
          child: letter == null
              ? const SizedBox.shrink(key: ValueKey('empty'))
              : Text(letter,
                  key: ValueKey(letter + k.toString()),
                  style: TextStyle(
                      fontSize: size * 0.56,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink)),
        ),
          ),
        ),
      ),
    );
  }
}
