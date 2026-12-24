import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';

class EyeBodyComparePage extends StatefulWidget {
  const EyeBodyComparePage({super.key});

  @override
  State<EyeBodyComparePage> createState() => _EyeBodyComparePageState();
}

class _EyeBodyComparePageState extends State<EyeBodyComparePage> {
  List<EyeBodyEntry> _entries = [];
  String? _pastDate;
  String _today = AppDateTime.todayKey();
  bool _loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loading) _load();
  }

  Future<void> _load() async {
    final entries = await AppScope.of(context).eyeBody.list();
    _entries = entries;
    _today = AppDateTime.todayKey();
    final past = entries.where((entry) => entry.recordedOn != _today).toList();
    _pastDate ??= past.isEmpty ? null : past.first.recordedOn;
    if (mounted) setState(() => _loading = false);
  }

  EyeBodyEntry? _byDate(String? date) {
    if (date == null) return null;
    for (final entry in _entries) {
      if (entry.recordedOn == date) return entry;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final pastDates =
        _entries.map((entry) => entry.recordedOn).where((d) => d != _today).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('눈바디 비교')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (pastDates.isEmpty)
            const SoftCard(child: Text('비교할 과거 기록이 없습니다.'))
          else
            SoftCard(
              child: DropdownButtonFormField<String>(
                initialValue: _pastDate,
                decoration: const InputDecoration(labelText: '과거 날짜'),
                items: pastDates
                    .map(
                      (date) => DropdownMenuItem(value: date, child: Text(date)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _pastDate = value),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _column('과거', _byDate(_pastDate))),
              const SizedBox(width: 12),
              Expanded(child: _column('오늘', _byDate(_today))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _column(String title, EyeBodyEntry? entry) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (entry == null)
            const Text(
              '기록 없음',
              style: TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            )
          else ...[
            Text(
              entry.recordedOn,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _image(entry.frontImagePath, '정면'),
            const SizedBox(height: 8),
            _image(entry.sideImagePath, '측면'),
            const SizedBox(height: 8),
            Text('체중 ${formatNumber(entry.weightKg ?? entry.inbody?.weightKg)} kg'),
            Text('골격근 ${formatNumber(entry.inbody?.skeletalMuscleKg)} kg'),
            Text('체지방 ${formatNumber(entry.inbody?.bodyFatPercent)} %'),
            Text('내장지방 ${formatNumber(entry.inbody?.visceralFat)}'),
          ],
        ],
      ),
    );
  }

  Widget _image(String? path, String label) {
    if (path == null || !File(path).existsSync()) {
      return Container(
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.canvasDeep,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          '$label 없음',
          style: const TextStyle(
            color: AppColors.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.file(File(path), height: 140, fit: BoxFit.cover),
    );
  }
}
