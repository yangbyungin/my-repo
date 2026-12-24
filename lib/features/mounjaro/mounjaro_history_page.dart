import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';

class MounjaroHistoryPage extends StatefulWidget {
  const MounjaroHistoryPage({super.key});

  @override
  State<MounjaroHistoryPage> createState() => _MounjaroHistoryPageState();
}

class _MounjaroHistoryPageState extends State<MounjaroHistoryPage> {
  Future<List<MounjaroDose>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context).mounjaro.list();
  }

  Future<void> _reload() async {
    setState(() {
      _future = AppScope.of(context).mounjaro.list();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('마운자로 기록 목록')),
      body: FutureBuilder<List<MounjaroDose>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyHint(text: '기록 없음');
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final dose = items[index];
              final amount = [
                if (dose.doseAmount != null) formatNumber(dose.doseAmount),
                if (dose.doseUnit != null && dose.doseUnit!.isNotEmpty)
                  dose.doseUnit,
              ].join(' ');
              return RecordTile(
                title: AppDateTime.formatDateTime(dose.dosedAt),
                subtitle: [
                  if (dose.site != null && dose.site!.isNotEmpty)
                    '부위 ${dose.site}',
                  if (amount.isNotEmpty) '용량 $amount',
                ].join(' · '),
                leading: const IconBlob(icon: Icons.medication_outlined),
                onDelete: () async {
                  final refresh = AppScope.refreshOf(context);
                  await AppScope.of(context).mounjaro.delete(dose.id!);
                  if (!mounted) return;
                  refresh();
                  await _reload();
                },
              );
            },
          );
        },
      ),
    );
  }
}
