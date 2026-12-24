import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../common/image_pick.dart';
import '../common/ui_kit.dart';
import 'meal_edit_page.dart';

class MealCapturePage extends StatefulWidget {
  const MealCapturePage({super.key});

  @override
  State<MealCapturePage> createState() => _MealCapturePageState();
}

class _MealCapturePageState extends State<MealCapturePage> {
  bool _busy = false;
  String? _status;

  Future<void> _manual() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const MealEditPage(source: 'manual'),
      ),
    );
    if (saved == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _fromImage(String source) async {
    final path = await pickImagePath(context);
    if (path == null || !mounted) return;
    final services = AppScope.of(context);
    setState(() {
      _busy = true;
      _status = '사진을 저장하는 중...';
    });
    try {
      final stored = await services.files.saveCopy(path, prefix: 'meal');
      List<MealItem> items = [MealItem(menuName: '')];
      String? raw;
      final canCall = await services.gemini.canCall();
      if (!canCall) {
        _status = 'Gemini 키가 없어 수동 입력으로 이어갑니다.';
      } else {
        setState(() => _status = 'Gemini로 분석하는 중...');
        try {
          final result = await services.gemini.analyzeMeal(stored);
          raw = result.rawJson;
          items = result.items
              .map(
                (item) => MealItem(
                  menuName: item.menuName,
                  kcal: item.kcal,
                  netCarbG: item.netCarbG,
                  proteinG: item.proteinG,
                  fatG: item.fatG,
                  sugarG: item.sugarG,
                  sodiumMg: item.sodiumMg,
                ),
              )
              .toList();
        } on AppException catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.message)),
            );
          }
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('분석에 실패했습니다. 직접 입력해 주세요.')),
            );
          }
        }
      }
      if (!mounted) return;
      final saved = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MealEditPage(
            initialItems: items,
            imagePath: stored,
            source: source,
            geminiRawJson: raw,
          ),
        ),
      );
      if (saved == true && mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _status = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('식단 기록')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SoftCard(
            child: Text(
              '음식 사진이나 배달앱 캡처를 올리면 분석 후 수정해서 저장합니다. 키가 없으면 바로 직접 입력합니다.',
              style: TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _CaptureChoice(
            icon: Icons.restaurant_outlined,
            title: '음식 사진',
            subtitle: '촬영하거나 갤러리에서 고릅니다',
            onTap: _busy ? null : () => _fromImage('photo'),
          ),
          _CaptureChoice(
            icon: Icons.delivery_dining_outlined,
            title: '배달앱 캡처',
            subtitle: '주문 화면을 올려 분석합니다',
            color: AppColors.mintSoft,
            iconColor: AppColors.mint,
            onTap: _busy ? null : () => _fromImage('delivery_capture'),
          ),
          _CaptureChoice(
            icon: Icons.edit_outlined,
            title: '직접 입력',
            subtitle: '메뉴와 영양 수치를 직접 적습니다',
            color: const Color(0xFFF3EDE6),
            iconColor: AppColors.muted,
            onTap: _busy ? null : _manual,
          ),
          if (_busy) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            if (_status != null) ...[
              const SizedBox(height: 12),
              Text(
                _status!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _CaptureChoice extends StatelessWidget {
  const _CaptureChoice({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.color = AppColors.peachSoft,
    this.iconColor = AppColors.peach,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color color;
  final Color iconColor;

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
