import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/image_pick.dart';
import '../common/ui_kit.dart';
import 'mounjaro_history_page.dart';

class MounjaroLogPage extends StatefulWidget {
  const MounjaroLogPage({super.key});

  @override
  State<MounjaroLogPage> createState() => _MounjaroLogPageState();
}

class _MounjaroLogPageState extends State<MounjaroLogPage> {
  DateTime _dosedAt = DateTime.now();
  final _site = TextEditingController();
  final _amount = TextEditingController();
  final _unit = TextEditingController();
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _site.dispose();
    _amount.dispose();
    _unit.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await AppScope.of(context).mounjaro.insert(
            MounjaroDose(
              dosedAt: _dosedAt,
              site: _site.text.trim().isEmpty ? null : _site.text.trim(),
              doseAmount: parseOptionalDouble(_amount.text),
              doseUnit: _unit.text.trim().isEmpty ? null : _unit.text.trim(),
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            ),
          );
      if (!mounted) return;
      AppScope.refreshOf(context)();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('투약 기록을 저장했습니다.')),
      );
      _site.clear();
      _amount.clear();
      _unit.clear();
      _note.clear();
      setState(() => _dosedAt = DateTime.now());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('마운자로 기록'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MounjaroHistoryPage()),
              );
            },
            child: const Text('기록 목록'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SoftCard(
            onTap: () async {
              final picked = await pickDateTime(context, _dosedAt);
              if (picked != null) setState(() => _dosedAt = picked);
            },
            child: Row(
              children: [
                const IconBlob(
                  icon: Icons.schedule_outlined,
                  color: AppColors.mintSoft,
                  iconColor: AppColors.mint,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '투약 일시',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        AppDateTime.formatDateTime(_dosedAt),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_calendar, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              children: [
                TextField(
                  controller: _site,
                  decoration: const InputDecoration(
                    labelText: '부위',
                    hintText: '직접 입력',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: '용량'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _unit,
                  decoration: const InputDecoration(
                    labelText: '용량 단위',
                    hintText: '직접 입력',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _note,
                  decoration: const InputDecoration(labelText: '메모'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? '저장 중...' : '저장'),
            ),
          ),
        ],
      ),
    );
  }
}
