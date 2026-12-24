import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';

class SupplementCheckPage extends StatefulWidget {
  const SupplementCheckPage({super.key});

  @override
  State<SupplementCheckPage> createState() => _SupplementCheckPageState();
}

class _SupplementCheckPageState extends State<SupplementCheckPage> {
  List<Supplement> _supplements = [];
  List<SupplementTimeSlot> _slots = [];
  Map<String, bool> _checks = {};
  bool _loading = true;
  final String _today = AppDateTime.todayKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _reload();
  }

  Future<void> _reload() async {
    final repo = AppScope.of(context).supplements;
    _supplements = await repo.listActive();
    _slots = await repo.listSlots();
    _checks = await repo.checksOn(_today);
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _addSupplement() async {
    final name = TextEditingController();
    final dose = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('영양제 등록'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: '이름'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: dose,
                decoration: const InputDecoration(labelText: '용량 설명 (선택)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('저장'),
            ),
          ],
        );
      },
    );
    if (ok == true && name.text.trim().isNotEmpty && mounted) {
      await AppScope.of(context).supplements.saveSupplement(
            Supplement(
              name: name.text.trim(),
              doseText: dose.text.trim().isEmpty ? null : dose.text.trim(),
              sortOrder: _supplements.length,
            ),
          );
      await _reload();
    }
    name.dispose();
    dose.dispose();
  }

  Future<void> _addSlot() async {
    final label = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('시간대 추가'),
          content: TextField(
            controller: label,
            decoration: const InputDecoration(labelText: '시간대 이름'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('저장'),
            ),
          ],
        );
      },
    );
    if (ok == true && label.text.trim().isNotEmpty && mounted) {
      await AppScope.of(context).supplements.saveSlot(
            SupplementTimeSlot(
              label: label.text.trim(),
              sortOrder: _slots.length,
            ),
          );
      await _reload();
    }
    label.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('영양제 체크'),
        actions: [
          IconButton(
            onPressed: _addSlot,
            icon: const Icon(Icons.schedule),
            tooltip: '시간대 추가',
          ),
          IconButton(
            onPressed: _addSupplement,
            icon: const Icon(Icons.add),
            tooltip: '영양제 등록',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _supplements.isEmpty || _slots.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _supplements.isEmpty && _slots.isEmpty
                          ? '영양제와 시간대를 직접 등록하면 체크할 수 있습니다.'
                          : _supplements.isEmpty
                              ? '영양제를 등록해 주세요.'
                              : '시간대를 추가해 주세요.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('오늘 $_today'),
                    const SizedBox(height: 12),
                    ..._supplements.map((supplement) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      supplement.doseText == null
                                          ? supplement.name
                                          : '${supplement.name} · ${supplement.doseText}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () async {
                                      await AppScope.of(context)
                                          .supplements
                                          .deleteSupplement(supplement.id!);
                                      await _reload();
                                    },
                                  ),
                                ],
                              ),
                              ..._slots.map((slot) {
                                final key = '${supplement.id}:${slot.id}';
                                final taken = _checks[key] ?? false;
                                return CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(slot.label),
                                  value: taken,
                                  onChanged: (value) async {
                                    await AppScope.of(context)
                                        .supplements
                                        .setTaken(
                                          supplementId: supplement.id!,
                                          timeSlotId: slot.id!,
                                          dayKey: _today,
                                          taken: value ?? false,
                                        );
                                    await _reload();
                                  },
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    }),
                    if (_slots.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        children: _slots
                            .map(
                              (slot) => InputChip(
                                label: Text(slot.label),
                                onDeleted: () async {
                                  await AppScope.of(context)
                                      .supplements
                                      .deleteSlot(slot.id!);
                                  await _reload();
                                },
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
    );
  }
}
