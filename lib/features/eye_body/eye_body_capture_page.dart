import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/image_pick.dart';
import '../common/ui_kit.dart';

class EyeBodyCapturePage extends StatefulWidget {
  const EyeBodyCapturePage({super.key, this.recordedOn});

  final String? recordedOn;

  @override
  State<EyeBodyCapturePage> createState() => _EyeBodyCapturePageState();
}

class _EyeBodyCapturePageState extends State<EyeBodyCapturePage> {
  late String _recordedOn;
  String? _front;
  String? _side;
  final _weight = TextEditingController();
  final _note = TextEditingController();
  InbodyRecord? _inbody;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _recordedOn = widget.recordedOn ?? AppDateTime.todayKey();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _load();
  }

  Future<void> _load() async {
    final services = AppScope.of(context);
    final existing = await services.eyeBody.getByDate(_recordedOn);
    final inbody = await services.inbody.latestOn(_recordedOn);
    if (existing != null) {
      _front = existing.frontImagePath;
      _side = existing.sideImagePath;
      _weight.text = formatEditableNumber(existing.weightKg);
      _note.text = existing.note ?? '';
    } else {
      _front = null;
      _side = null;
      _note.clear();
      _weight.text = formatEditableNumber(inbody?.weightKg);
    }
    _inbody = inbody;
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _weight.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(bool front) async {
    final path = await pickImagePath(context);
    if (path == null || !mounted) return;
    final stored = await AppScope.of(context).files.saveCopy(
          path,
          prefix: front ? 'eyebody_front' : 'eyebody_side',
        );
    setState(() {
      if (front) {
        _front = stored;
      } else {
        _side = stored;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final weight = parseOptionalDouble(_weight.text) ?? _inbody?.weightKg;
      await AppScope.of(context).eyeBody.save(
            EyeBodyEntry(
              recordedOn: _recordedOn,
              frontImagePath: _front,
              sideImagePath: _side,
              inbodyRecordId: _inbody?.id,
              weightKg: weight,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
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
      appBar: AppBar(title: const Text('눈바디 기록')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          SoftCard(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.tryParse(_recordedOn) ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now().add(const Duration(days: 1)),
              );
              if (picked != null) {
                setState(() {
                  _recordedOn = AppDateTime.formatDate(picked);
                  _loading = true;
                });
                await _load();
              }
            },
            child: Row(
              children: [
                const IconBlob(icon: Icons.calendar_today_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '날짜',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _recordedOn,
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
          const SizedBox(height: 12),
          _photoSlot('정면', _front, () => _pick(true)),
          _photoSlot('측면', _side, () => _pick(false)),
          SoftCard(
            color: AppColors.mintSoft,
            child: Text(
              _inbody == null
                  ? '이 날짜의 인바디 기록이 없습니다. 체중은 직접 입력할 수 있습니다.'
                  : '연결된 인바디: 체중 ${formatNumber(_inbody!.weightKg)} kg · 골격근 ${formatNumber(_inbody!.skeletalMuscleKg)} kg · 체지방 ${formatNumber(_inbody!.bodyFatPercent)} % · 내장지방 ${formatNumber(_inbody!.visceralFat)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(
              children: [
                TextField(
                  controller: _weight,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: '체중 (kg)'),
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

  Widget _photoSlot(String label, String? path, VoidCallback onPick) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SoftCard(
        onTap: onPick,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.add_a_photo_outlined, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 10),
            if (path == null)
              Container(
                height: 140,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.canvasDeep,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  '사진 없음',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            else if (File(path).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(path),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Text('파일을 찾을 수 없습니다.'),
          ],
        ),
      ),
    );
  }
}
