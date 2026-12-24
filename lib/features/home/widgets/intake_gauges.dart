import 'package:material_ui/material_ui.dart';

import '../../../data/models/models.dart';
import '../../common/form_utils.dart';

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
    return Column(
      children: [
        _GaugeRow(
          label: '칼로리',
          unit: 'kcal',
          value: intake.kcal,
          goal: goals.kcal,
        ),
        _GaugeRow(
          label: '순탄수',
          unit: 'g',
          value: intake.netCarbG,
          goal: goals.netCarbG,
        ),
        _GaugeRow(
          label: '단백질',
          unit: 'g',
          value: intake.proteinG,
          goal: goals.proteinG,
        ),
        _GaugeRow(
          label: '지방',
          unit: 'g',
          value: intake.fatG,
          goal: goals.fatG,
        ),
      ],
    );
  }
}

class _GaugeRow extends StatelessWidget {
  const _GaugeRow({
    required this.label,
    required this.unit,
    required this.value,
    required this.goal,
  });

  final String label;
  final String unit;
  final double value;
  final double goal;

  @override
  Widget build(BuildContext context) {
    final ratio = goal <= 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    final over = goal > 0 && value > goal;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text(
                '${formatNumber(value)} / ${formatNumber(goal)} $unit',
                style: TextStyle(
                  color: over ? Theme.of(context).colorScheme.error : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            borderRadius: BorderRadius.circular(8),
            color: over ? Theme.of(context).colorScheme.error : null,
          ),
        ],
      ),
    );
  }
}
