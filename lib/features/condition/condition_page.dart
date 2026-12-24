import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';

class ConditionPage extends StatefulWidget {
  const ConditionPage({super.key});

  @override
  State<ConditionPage> createState() => _ConditionPageState();
}

class _ConditionPageState extends State<ConditionPage> {
  bool? _bloating;
  bool? _gas;
  bool? _bowel;
  final _note = TextEditingController();
  Future<List<ConditionLog>>? _future;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context).condition.list();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await AppScope.of(context).condition.insert(
          ConditionLog(
            loggedAt: DateTime.now(),
            bloating: _bloating,
            gas: _gas,
            bowelMovement: _bowel,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          ),
        );
      if (!mounted) return;
      _note.clear();
      setState(() {
        _bloating = null;
        _gas = null;
        _bowel = null;
        _future = AppScope.of(context).condition.list();
      });
      AppScope.refreshOf(context)();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('컨디션')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('배 빵빵함, 가스, 화장실(대변) 여부를 기록합니다.'),
          const SizedBox(height: 12),
          _choice('배 빵빵함', _bloating, (value) => setState(() => _bloating = value)),
          _choice('가스', _gas, (value) => setState(() => _gas = value)),
          _choice('화장실(대변)', _bowel, (value) => setState(() => _bowel = value)),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: '메모'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '저장 중...' : '기록 저장'),
          ),
          const SizedBox(height: 24),
          Text('이전 기록', style: Theme.of(context).textTheme.titleMedium),
          FutureBuilder<List<ConditionLog>>(
            future: _future,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final logs = snapshot.data!;
              if (logs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('아직 기록이 없습니다.'),
                );
              }
              return Column(
                children: logs.map((log) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppDateTime.formatDateTime(log.loggedAt)),
                    subtitle: Text(
                      '배 빵빵함 ${yesNoLabel(log.bloating)} · 가스 ${yesNoLabel(log.gas)} · 화장실 ${yesNoLabel(log.bowelMovement)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await AppScope.of(context).condition.delete(log.id!);
                        setState(() {
                          _future = AppScope.of(context).condition.list();
                        });
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _choice(String label, bool? value, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'unset', label: Text('미입력')),
              ButtonSegment(value: 'yes', label: Text('예')),
              ButtonSegment(value: 'no', label: Text('아니오')),
            ],
            selected: {
              value == null ? 'unset' : (value ? 'yes' : 'no'),
            },
            onSelectionChanged: (selected) {
              final key = selected.first;
              if (key == 'unset') {
                onChanged(null);
              } else {
                onChanged(key == 'yes');
              }
            },
          ),
        ],
      ),
    );
  }
}
