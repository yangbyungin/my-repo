import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_time.dart';
import '../../../data/models/models.dart';
import '../../common/form_utils.dart';
import '../../common/ui_kit.dart';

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
      return SoftCard(
        onTap: onOpenLog,
        child: const Row(
          children: [
            IconBlob(
              icon: Icons.timer_outlined,
              color: AppColors.mintSoft,
              iconColor: AppColors.mint,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '마운자로',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '기록 없음',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.muted),
          ],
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
    return SoftCard(
      onTap: onOpenLog,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBlob(
                icon: Icons.timer_outlined,
                color: AppColors.mintSoft,
                iconColor: AppColors.mint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '마운자로',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    if (state.inPeakWindow) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mintSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '약효 피크 구간 24~72시간',
                          style: TextStyle(
                            color: AppColors.mint,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '투약 후 $hours시간 $minutes분 경과',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '마지막 투약: ${AppDateTime.formatDateTime(dose.dosedAt)}',
            style: const TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (dose.site != null && dose.site!.trim().isNotEmpty)
            Text(
              '부위: ${dose.site}',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (doseText.isNotEmpty)
            Text(
              '용량: $doseText',
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
