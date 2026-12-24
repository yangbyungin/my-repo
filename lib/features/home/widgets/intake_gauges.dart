import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';
import '../../common/form_utils.dart';
import '../../common/ui_kit.dart';

class IntakeGauges extends StatelessWidget {
  const IntakeGauges({
    super.key,
    required this.intake,
    required this.goals,
  });

  final DailyIntake intake;
  final NutritionGoals goals;

  @override
  Widget build(BuildContext context) {
    final remaining = goals.kcal - intake.kcal;
    final over = remaining < 0;
    final ratio = goals.kcal <= 0 ? 0.0 : (intake.kcal / goals.kcal).clamp(0.0, 1.0);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '오늘 섭취',
            style: TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatNumber(intake.kcal),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                  height: 1,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '/ ${formatNumber(goals.kcal)} kcal',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 118,
            child: CustomPaint(
              painter: _ArcGaugePainter(
                progress: ratio,
                over: over,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Text(
                    over
                        ? '목표보다 ${formatNumber(-remaining)} kcal 더 먹었어요'
                        : '${formatNumber(remaining)} kcal 더 먹을 수 있어요',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: over ? AppColors.danger : AppColors.mint,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _MacroPill(
                label: '순탄',
                percent: _percent(intake.netCarbG, goals.netCarbG),
                color: AppColors.carb,
              ),
              const SizedBox(width: 8),
              _MacroPill(
                label: '단백질',
                percent: _percent(intake.proteinG, goals.proteinG),
                color: AppColors.protein,
              ),
              const SizedBox(width: 8),
              _MacroPill(
                label: '지방',
                percent: _percent(intake.fatG, goals.fatG),
                color: AppColors.fat,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MacroRow(
            label: '순탄수',
            value: intake.netCarbG,
            goal: goals.netCarbG,
            color: AppColors.carb,
          ),
          _MacroRow(
            label: '단백질',
            value: intake.proteinG,
            goal: goals.proteinG,
            color: AppColors.protein,
          ),
          _MacroRow(
            label: '지방',
            value: intake.fatG,
            goal: goals.fatG,
            color: AppColors.fat,
            last: true,
          ),
        ],
      ),
    );
  }

  int _percent(double value, double goal) {
    if (goal <= 0) return 0;
    return ((value / goal) * 100).round();
  }
}

class _MacroPill extends StatelessWidget {
  const _MacroPill({
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            Text(
              '$percent%',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
    this.last = false,
  });

  final String label;
  final double value;
  final double goal;
  final Color color;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final ratio = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    final over = goal > 0 && value > goal;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${formatNumber(value)} / ${formatNumber(goal)} g',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: over ? AppColors.danger : AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.canvasDeep,
              color: over ? AppColors.danger : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  _ArcGaugePainter({required this.progress, required this.over});

  final double progress;
  final bool over;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 14.0;
    final rect = Rect.fromLTWH(
      stroke,
      stroke,
      size.width - stroke * 2,
      (size.height - stroke) * 2,
    );
    final bg = Paint()
      ..color = AppColors.canvasDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..color = over ? AppColors.danger : AppColors.peach
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    const start = math.pi;
    const sweep = math.pi;
    canvas.drawArc(rect, start, sweep, false, bg);
    canvas.drawArc(rect, start, sweep * progress, false, fg);
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.over != over;
  }
}
