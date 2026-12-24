import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../common/ui_kit.dart';
import '../condition/condition_page.dart';
import '../condition/supplement_check_page.dart';
import '../mounjaro/mounjaro_log_page.dart';
import '../settings/settings_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const PageIntro(
              title: '마이',
              subtitle: '기록과 설정을 한곳에서 관리합니다.',
            ),
            _MenuCard(
              icon: Icons.medication_outlined,
              color: AppColors.peachSoft,
              iconColor: AppColors.peach,
              title: '마운자로 기록',
              subtitle: '투약 일시, 부위, 용량',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MounjaroLogPage()),
                );
              },
            ),
            _MenuCard(
              icon: Icons.favorite_outline,
              color: AppColors.mintSoft,
              iconColor: AppColors.mint,
              title: '컨디션',
              subtitle: '배 빵빵함, 가스, 화장실 여부',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ConditionPage()),
                );
              },
            ),
            _MenuCard(
              icon: Icons.check_box_outlined,
              color: const Color(0xFFE7F0FA),
              iconColor: AppColors.protein,
              title: '영양제 체크',
              subtitle: '직접 등록한 영양제와 시간대',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SupplementCheckPage(),
                  ),
                );
              },
            ),
            _MenuCard(
              icon: Icons.settings_outlined,
              color: const Color(0xFFF3EDE6),
              iconColor: AppColors.muted,
              title: '설정',
              subtitle: 'Gemini 키와 일일 영양 목표',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: onTap,
        child: Row(
          children: [
            IconBlob(icon: icon, color: color, iconColor: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
