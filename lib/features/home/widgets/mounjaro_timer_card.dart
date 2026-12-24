import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_time.dart';
import '../../../data/models/models.dart';
import '../../common/form_utils.dart';

class MounjaroTimerCard extends StatelessWidget {
  const MounjaroTimerCard({
    super.key,
    required this.state,
    required this.onOpenLog,
  });

  final MounjaroTimerState state;
  final VoidCallback onOpenLog;

  @override
  Widget build(BuildContext context) {
    if (!state.hasRecord || state.dose == null) {
      return Card(
        child: ListTile(
          title: const Text('마운자로'),
          subtitle: const Text('기록 없음'),
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpenLog,
        ),
      );
    }
    final dose = state.dose!;
    final elapsed = state.elapsed ?? Duration.zero;
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes.remainder(60);
    final doseText = [
      if (dose.doseAmount != null) formatNumber(dose.doseAmount),
      if (dose.doseUnit != null && dose.doseUnit!.trim().isNotEmpty)
        dose.doseUnit!.trim(),
    ].join(' ');
    return Card(
      child: InkWell(
        onTap: onOpenLog,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '마운자로',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (state.inPeakWindow)
                    Chip(
                      label: const Text('약효 피크 구간 24~72시간'),
                      visualDensity: VisualDensity.compact,
                      backgroundColor:
                          Theme.of(context).colorScheme.secondaryContainer,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text('투약 후 $hours시간 $minutes분 경과'),
              Text('마지막 투약: ${AppDateTime.formatDateTime(dose.dosedAt)}'),
              if (dose.site != null && dose.site!.trim().isNotEmpty)
                Text('부위: ${dose.site}'),
              if (doseText.isNotEmpty) Text('용량: $doseText'),
            ],
          ),
        ),
      ),
    );
  }
}
