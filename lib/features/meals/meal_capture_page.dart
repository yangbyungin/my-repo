import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/models.dart';
import '../common/image_pick.dart';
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
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('음식 사진이나 배달앱 캡처를 올리면 분석 후 수정해서 저장합니다. 키가 없으면 바로 직접 입력합니다.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : () => _fromImage('photo'),
              icon: const Icon(Icons.restaurant),
              label: const Text('음식 사진'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : () => _fromImage('delivery_capture'),
              icon: const Icon(Icons.delivery_dining),
              label: const Text('배달앱 캡처'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _manual,
              icon: const Icon(Icons.edit),
              label: const Text('직접 입력'),
            ),
            if (_busy) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
              if (_status != null) ...[
                const SizedBox(height: 12),
                Text(_status!, textAlign: TextAlign.center),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
