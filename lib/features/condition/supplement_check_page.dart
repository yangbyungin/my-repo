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
  int _reloadGeneration = 0;

  String get _today => AppDateTime.todayKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _reload();
  }

  Future<void> _reload() async {
    final generation = ++_reloadGeneration;
    final repo = AppScope.of(context).supplements;
    final day = _today;
    final supplements = await repo.listActive();
    final slots = await repo.listSlots();
    final checks = await repo.checksOn(day);
    if (!mounted || generation != _reloadGeneration) return;
    setState(() {
      _supplements = supplements;
      _slots = slots;
      _checks = checks;
      _loading = false;
    });
  }

  Future<void> _addSupplement() async {
    final result = await showDialog<_SupplementDraft>(
      context: context,
      builder: (context) => const _SupplementDialog(),
    );
    if (result == null || result.name.isEmpty || !mounted) return;
    await AppScope.of(context).supplements.saveSupplement(
          Supplement(
            name: result.name,
            doseText: result.doseText,
            sortOrder: _supplements.length,
          ),
        );
    await _reload();
  }

  Future<void> _addSlot() async {
    final label = await showDialog<String>(
      context: context,
      builder: (context) => const _SlotDialog(),
    );
    if (label == null || label.isEmpty || !mounted) return;
    await AppScope.of(context).supplements.saveSlot(
          SupplementTimeSlot(
            label: label,
            sortOrder: _slots.length,
          ),
        );
    await _reload();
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
          : _supplements.isEmpty && _slots.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '영양제와 시간대를 직접 등록하면 체크할 수 있습니다.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('오늘 $_today'),
                    if (_slots.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 12),
                        child: Text('시간대를 추가하면 복용 체크를 할 수 있습니다.'),
                      ),
                    if (_supplements.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8, bottom: 12),
                        child: Text('영양제를 등록해 주세요.'),
                      ),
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
                                    final day = _today;
                                    await AppScope.of(context)
                                        .supplements
                                        .setTaken(
                                          supplementId: supplement.id!,
                                          timeSlotId: slot.id!,
                                          dayKey: day,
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

class _SupplementDraft {
  const _SupplementDraft({required this.name, this.doseText});

  final String name;
  final String? doseText;
}

class _SupplementDialog extends StatefulWidget {
  const _SupplementDialog();

  @override
  State<_SupplementDialog> createState() => _SupplementDialogState();
}

class _SupplementDialogState extends State<_SupplementDialog> {
  final _name = TextEditingController();
  final _dose = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('영양제 등록'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: '이름'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _dose,
            decoration: const InputDecoration(labelText: '용량 설명 (선택)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              _SupplementDraft(
                name: _name.text.trim(),
                doseText:
                    _dose.text.trim().isEmpty ? null : _dose.text.trim(),
              ),
            );
          },
          child: const Text('저장'),
        ),
      ],
    );
  }
}

class _SlotDialog extends StatefulWidget {
  const _SlotDialog();

  @override
  State<_SlotDialog> createState() => _SlotDialogState();
}

class _SlotDialogState extends State<_SlotDialog> {
  final _label = TextEditingController();

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('시간대 추가'),
      content: TextField(
        controller: _label,
        decoration: const InputDecoration(labelText: '시간대 이름'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _label.text.trim()),
          child: const Text('저장'),
        ),
      ],
    );
  }
}
