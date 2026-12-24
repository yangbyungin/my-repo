import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';
import 'eye_body_capture_page.dart';
import 'eye_body_compare_page.dart';

class EyeBodyListPage extends StatefulWidget {
  const EyeBodyListPage({super.key});

  @override
  State<EyeBodyListPage> createState() => _EyeBodyListPageState();
}

class _EyeBodyListPageState extends State<EyeBodyListPage> {
  Future<List<EyeBodyEntry>>? _future;
  int _tick = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = context.dependOnInheritedWidgetOfExactType<AppScope>()!.refreshTick;
    if (_tick != tick) {
      _tick = tick;
      _future = AppScope.of(context).eyeBody.list();
    }
  }

  Future<void> _reload() async {
    setState(() {
      _future = AppScope.of(context).eyeBody.list();
    });
    await _future;
  }

  Future<void> _openCapture() async {
    final refresh = AppScope.refreshOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EyeBodyCapturePage()),
    );
    if (!mounted) return;
    refresh();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCapture,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('기록'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<EyeBodyEntry>>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final entries = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                PageIntro(
                  title: '눈바디',
                  subtitle: '날짜별 정면·측면 사진을 그날 수치와 묶습니다.',
                  trailing: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EyeBodyComparePage(),
                        ),
                      );
                    },
                    child: const Text('비교'),
                  ),
                ),
                if (entries.isEmpty)
                  const EmptyHint(text: '아직 눈바디 기록이 없습니다.')
                else
                  ...entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SoftCard(
                        onTap: () async {
                          final refresh = AppScope.refreshOf(context);
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EyeBodyCapturePage(
                                recordedOn: entry.recordedOn,
                              ),
                            ),
                          );
                          if (!mounted) return;
                          refresh();
                          await _reload();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.recordedOn,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _thumb(entry.frontImagePath, '정면'),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _thumb(entry.sideImagePath, '측면'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '체중 ${formatNumber(entry.weightKg ?? entry.inbody?.weightKg)} kg · 골격근 ${formatNumber(entry.inbody?.skeletalMuscleKg)} kg · 체지방 ${formatNumber(entry.inbody?.bodyFatPercent)} % · 내장지방 ${formatNumber(entry.inbody?.visceralFat)}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _thumb(String? path, String label) {
    if (path == null || !File(path).existsSync()) {
      return Container(
        height: 110,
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
      child: Image.file(File(path), height: 110, fit: BoxFit.cover),
    );
  }
}
