import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/constants/gemini_defaults.dart';
import '../../core/theme/app_colors.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _key = TextEditingController();
  final _model = TextEditingController();
  final _kcal = TextEditingController();
  final _carb = TextEditingController();
  final _protein = TextEditingController();
  final _fat = TextEditingController();
  bool _loading = true;
  bool _obscure = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _load();
  }

  Future<void> _load() async {
    final services = AppScope.of(context);
    final settings = await services.settings.get();
    final goals = await services.goals.get();
    _key.text = settings.geminiApiKey ?? '';
    _model.text = settings.geminiModel ?? '';
    _kcal.text = formatEditableNumber(goals.kcal);
    _carb.text = formatEditableNumber(goals.netCarbG);
    _protein.text = formatEditableNumber(goals.proteinG);
    _fat.text = formatEditableNumber(goals.fatG);
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    _kcal.dispose();
    _carb.dispose();
    _protein.dispose();
    _fat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final kcal = parseOptionalDouble(_kcal.text);
    final carb = parseOptionalDouble(_carb.text);
    final protein = parseOptionalDouble(_protein.text);
    final fat = parseOptionalDouble(_fat.text);
    if (kcal == null || carb == null || protein == null || fat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('영양 목표 네 가지를 숫자로 입력해 주세요.')),
      );
      return;
    }
    final services = AppScope.of(context);
    await services.settings.save(
      geminiApiKey: _key.text,
      geminiModel: _model.text,
    );
    final current = await services.goals.get();
    await services.goals.save(
      current.copyWith(
        kcal: kcal,
        netCarbG: carb,
        proteinG: protein,
        fatG: fat,
      ),
    );
    if (!mounted) return;
    AppScope.refreshOf(context)();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('설정을 저장했습니다.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SoftCard(
            child: Text(
              'Gemini API 키는 이 기기에만 저장됩니다. 비워 두면 사진 분석을 건너뛰고 직접 입력합니다.',
              style: TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              children: [
                TextField(
                  controller: _key,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Gemini API 키',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _model,
                  decoration: InputDecoration(
                    labelText: 'Gemini 모델',
                    hintText: '비우면 ${GeminiDefaults.flashModel}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionLabel('일일 영양 목표'),
          SoftCard(
            child: Column(
              children: [
                _num(_kcal, '칼로리 (kcal)'),
                _num(_carb, '순탄수 (g)'),
                _num(_protein, '단백질 (g)'),
                _num(_fat, '지방 (g)'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _save, child: const Text('저장')),
          ),
        ],
      ),
    );
  }

  Widget _num(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
