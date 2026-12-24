import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';
import 'inbody_capture_page.dart';

class InbodyListPage extends StatefulWidget {
  const InbodyListPage({super.key});

  @override
  State<InbodyListPage> createState() => _InbodyListPageState();
}

class _InbodyListPageState extends State<InbodyListPage> {
  Future<List<InbodyRecord>>? _future;
  int _tick = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = context.dependOnInheritedWidgetOfExactType<AppScope>()!.refreshTick;
    if (_tick != tick) {
      _tick = tick;
      _future = AppScope.of(context).inbody.list();
    }
  }

  Future<void> _reload() async {
    setState(() {
      _future = AppScope.of(context).inbody.list();
    });
    await _future;
  }

  Future<void> _openCapture() async {
    final refresh = AppScope.refreshOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const InbodyCapturePage()),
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
        icon: const Icon(Icons.add),
        label: const Text('기록'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<InbodyRecord>>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final records = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                const PageIntro(
                  title: '인바디',
                  subtitle: '결과 화면 캡처를 올리거나 숫자를 직접 적습니다.',
                ),
                if (records.isEmpty)
                  const EmptyHint(text: '아직 인바디 기록이 없습니다.')
                else
                  ...records.map((record) {
                    return RecordTile(
                      title: AppDateTime.formatDateTime(record.measuredAt),
                      subtitle:
                          '체중 ${formatNumber(record.weightKg)} kg · 골격근 ${formatNumber(record.skeletalMuscleKg)} kg · 체지방 ${formatNumber(record.bodyFatPercent)} % · 내장지방 ${formatNumber(record.visceralFat)}',
                      leading: const IconBlob(
                        icon: Icons.monitor_weight_outlined,
                      ),
                      onTap: () async {
                        final refresh = AppScope.refreshOf(context);
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                InbodyCapturePage(recordId: record.id),
                          ),
                        );
                        if (!mounted) return;
                        refresh();
                        await _reload();
                      },
                      onDelete: () async {
                        final services = AppScope.of(context);
                        final refresh = AppScope.refreshOf(context);
                        await services.inbody.delete(record.id!);
                        await services.files.deleteIfExists(record.imagePath);
                        if (!mounted) return;
                        refresh();
                        await _reload();
                      },
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}
