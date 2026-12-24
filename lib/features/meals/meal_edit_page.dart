import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/image_pick.dart';
import '../common/ui_kit.dart';

class MealEditPage extends StatefulWidget {
  const MealEditPage({
    super.key,
    this.mealId,
    this.initialItems,
    this.imagePath,
    this.source = 'manual',
    this.geminiRawJson,
  });

  final int? mealId;
  final List<MealItem>? initialItems;
  final String? imagePath;
  final String source;
  final String? geminiRawJson;

  @override
  State<MealEditPage> createState() => _MealEditPageState();
}

class _MealEditPageState extends State<MealEditPage> {
  final _note = TextEditingController();
  DateTime _eatenAt = DateTime.now();
  late List<_ItemEditors> _items;
  String? _imagePath;
  String _source = 'manual';
  String? _geminiRawJson;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _imagePath = widget.imagePath;
    _source = widget.source;
    _geminiRawJson = widget.geminiRawJson;
    _items = (widget.initialItems ?? [MealItem(menuName: '')])
        .map(_ItemEditors.fromItem)
        .toList();
    if (_items.isEmpty) {
      _items = [_ItemEditors.fromItem(MealItem(menuName: ''))];
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    if (widget.mealId == null) {
      setState(() => _loading = false);
      return;
    }
    final meal = await AppScope.of(context).meals.getById(widget.mealId!);
    if (!mounted) return;
    if (meal != null) {
      _eatenAt = meal.eatenAt;
      _note.text = meal.note ?? '';
      _imagePath = meal.imagePath;
      _source = meal.source;
      _geminiRawJson = meal.geminiRawJson;
      _items = meal.items.map(_ItemEditors.fromItem).toList();
      if (_items.isEmpty) {
        _items = [_ItemEditors.fromItem(MealItem(menuName: ''))];
      }
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _note.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final items = <MealItem>[];
    for (final editor in _items) {
      final name = editor.name.text.trim();
      if (name.isEmpty) continue;
      items.add(
        MealItem(
          menuName: name,
          kcal: parseOptionalDouble(editor.kcal.text),
          netCarbG: parseOptionalDouble(editor.netCarb.text),
          proteinG: parseOptionalDouble(editor.protein.text),
          fatG: parseOptionalDouble(editor.fat.text),
          sugarG: parseOptionalDouble(editor.sugar.text),
          sodiumMg: parseOptionalDouble(editor.sodium.text),
          userEdited: true,
        ),
      );
    }
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('메뉴명을 하나 이상 입력해 주세요.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await AppScope.of(context).meals.save(
            Meal(
              id: widget.mealId,
              eatenAt: _eatenAt,
              source: _source,
              imagePath: _imagePath,
              geminiRawJson: _geminiRawJson,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
              items: items,
            ),
          );
      if (!mounted) return;
      AppScope.refreshOf(context)();
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? '식단 저장' : '식단 수정'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_imagePath != null && File(_imagePath!).existsSync())
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.file(
                  File(_imagePath!),
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          SoftCard(
            onTap: () async {
              final picked = await pickDateTime(context, _eatenAt);
              if (picked != null) setState(() => _eatenAt = picked);
            },
            child: Row(
              children: [
                const IconBlob(icon: Icons.schedule_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '식사 일시',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        AppDateTime.formatDateTime(_eatenAt),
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
          ..._items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SoftCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '메뉴 ${index + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        if (_items.length > 1)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                item.dispose();
                                _items.removeAt(index);
                              });
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                      ],
                    ),
                    TextField(
                      controller: item.name,
                      decoration: const InputDecoration(labelText: '메뉴명'),
                    ),
                    const SizedBox(height: 8),
                    _numField(item.kcal, '칼로리 (kcal)'),
                    _numField(item.netCarb, '순탄수화물 (g)'),
                    _numField(item.protein, '단백질 (g)'),
                    _numField(item.fat, '지방 (g)'),
                    _numField(item.sugar, '당류 (g)'),
                    _numField(item.sodium, '나트륨 (mg)'),
                  ],
                ),
              ),
            );
          }),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _items.add(_ItemEditors.fromItem(MealItem(menuName: '')));
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('메뉴 추가'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: '메모'),
            maxLines: 2,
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

  Widget _numField(TextEditingController controller, String label) {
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

class _ItemEditors {
  _ItemEditors({
    required this.name,
    required this.kcal,
    required this.netCarb,
    required this.protein,
    required this.fat,
    required this.sugar,
    required this.sodium,
  });

  final TextEditingController name;
  final TextEditingController kcal;
  final TextEditingController netCarb;
  final TextEditingController protein;
  final TextEditingController fat;
  final TextEditingController sugar;
  final TextEditingController sodium;

  factory _ItemEditors.fromItem(MealItem item) {
    String text(double? value) => formatEditableNumber(value);
    return _ItemEditors(
      name: TextEditingController(text: item.menuName),
      kcal: TextEditingController(text: text(item.kcal)),
      netCarb: TextEditingController(text: text(item.netCarbG)),
      protein: TextEditingController(text: text(item.proteinG)),
      fat: TextEditingController(text: text(item.fatG)),
      sugar: TextEditingController(text: text(item.sugarG)),
      sodium: TextEditingController(text: text(item.sodiumMg)),
    );
  }

  void dispose() {
    name.dispose();
    kcal.dispose();
    netCarb.dispose();
    protein.dispose();
    fat.dispose();
    sugar.dispose();
    sodium.dispose();
  }
}
