import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/errors/app_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/image_pick.dart';
import '../common/ui_kit.dart';

class InbodyCapturePage extends StatefulWidget {
  const InbodyCapturePage({super.key, this.recordId});

  final int? recordId;

  @override
  State<InbodyCapturePage> createState() => _InbodyCapturePageState();
}

class _InbodyCapturePageState extends State<InbodyCapturePage> {
  DateTime _measuredAt = DateTime.now();
  final _weight = TextEditingController();
  final _muscle = TextEditingController();
  final _fat = TextEditingController();
  final _visceral = TextEditingController();
  final _note = TextEditingController();
  String? _imagePath;
  String? _rawJson;
  String _source = 'manual';
  bool _busy = false;
  bool _loading = true;
  String? _healthNote;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) {
      _bootstrap();
    }
  }

  Future<void> _bootstrap() async {
    final services = AppScope.of(context);
    final available = await services.healthConnect.isAvailable();
    _healthNote = available
        ? null
        : 'Health Connect는 아직 연결되지 않았습니다. 캡처 파싱이나 직접 입력으로 저장합니다.';
    if (widget.recordId != null) {
      final record = await services.inbody.getById(widget.recordId!);
      if (record != null) {
        _measuredAt = record.measuredAt;
        _weight.text = formatEditableNumber(record.weightKg);
        _muscle.text = formatEditableNumber(record.skeletalMuscleKg);
        _fat.text = formatEditableNumber(record.bodyFatPercent);
        _visceral.text = formatEditableNumber(record.visceralFat);
        _note.text = record.note ?? '';
        _imagePath = record.imagePath;
        _rawJson = record.geminiRawJson;
        _source = record.source;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _weight.dispose();
    _muscle.dispose();
    _fat.dispose();
    _visceral.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final path = await pickImagePath(context);
    if (path == null || !mounted) return;
    final services = AppScope.of(context);
    setState(() => _busy = true);
    try {
      final stored = await services.files.saveCopy(path, prefix: 'inbody');
      _imagePath = stored;
      final canCall = await services.gemini.canCall();
      if (!canCall) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gemini 키가 없어 직접 입력해 주세요.')),
          );
        }
      } else {
        try {
          final result = await services.gemini.analyzeInbody(stored);
          _rawJson = result.rawJson;
          _source = 'capture_gemini';
          if (result.weightKg != null) {
            _weight.text = formatEditableNumber(result.weightKg);
          }
          if (result.skeletalMuscleKg != null) {
            _muscle.text = formatEditableNumber(result.skeletalMuscleKg);
          }
          if (result.bodyFatPercent != null) {
            _fat.text = formatEditableNumber(result.bodyFatPercent);
          }
          if (result.visceralFat != null) {
            _visceral.text = formatEditableNumber(result.visceralFat);
          }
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
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await AppScope.of(context).inbody.save(
            InbodyRecord(
              id: widget.recordId,
              measuredAt: _measuredAt,
              weightKg: parseOptionalDouble(_weight.text),
              skeletalMuscleKg: parseOptionalDouble(_muscle.text),
              bodyFatPercent: parseOptionalDouble(_fat.text),
              visceralFat: parseOptionalDouble(_visceral.text),
              source: _source,
              imagePath: _imagePath,
              geminiRawJson: _rawJson,
              note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            ),
          );
      if (!mounted) return;
      AppScope.refreshOf(context)();
      Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('인바디 기록')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (_healthNote != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SoftCard(
                color: AppColors.mintSoft,
                child: Text(
                  _healthNote!,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ),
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
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : _capture,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('결과 화면 캡처 올리기'),
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            onTap: () async {
              final picked = await pickDateTime(context, _measuredAt);
              if (picked != null) setState(() => _measuredAt = picked);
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
                        '측정 일시',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        AppDateTime.formatDateTime(_measuredAt),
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
                _field(_weight, '체중 (kg)'),
                _field(_muscle, '골격근량 (kg)'),
                _field(_fat, '체지방률 (%)'),
                _field(_visceral, '내장지방'),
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
              onPressed: _busy ? null : _save,
              child: Text(_busy ? '처리 중...' : '저장'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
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
