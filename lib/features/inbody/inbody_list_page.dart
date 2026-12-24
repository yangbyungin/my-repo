import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('인바디')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final refresh = AppScope.refreshOf(context);
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const InbodyCapturePage()),
          );
          if (!mounted) return;
          refresh();
          await _reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('기록'),
      ),
      body: FutureBuilder<List<InbodyRecord>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final records = snapshot.data!;
          if (records.isEmpty) {
            return const Center(child: Text('아직 인바디 기록이 없습니다.'));
          }
          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return ListTile(
                title: Text(AppDateTime.formatDateTime(record.measuredAt)),
                subtitle: Text(
                  '체중 ${formatNumber(record.weightKg)} kg · 골격근 ${formatNumber(record.skeletalMuscleKg)} kg · 체지방 ${formatNumber(record.bodyFatPercent)} % · 내장지방 ${formatNumber(record.visceralFat)}',
                ),
                onTap: () async {
                  final refresh = AppScope.refreshOf(context);
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InbodyCapturePage(recordId: record.id),
                    ),
                  );
                  if (!mounted) return;
                  refresh();
                  await _reload();
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final services = AppScope.of(context);
                    final refresh = AppScope.refreshOf(context);
                    await services.inbody.delete(record.id!);
                    await services.files.deleteIfExists(record.imagePath);
                    if (!mounted) return;
                    refresh();
                    await _reload();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
