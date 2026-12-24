import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('눈바디'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EyeBodyComparePage()),
              );
            },
            child: const Text('비교'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final refresh = AppScope.refreshOf(context);
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const EyeBodyCapturePage()),
          );
          if (!mounted) return;
          refresh();
          await _reload();
        },
        icon: const Icon(Icons.add_a_photo),
        label: const Text('기록'),
      ),
      body: FutureBuilder<List<EyeBodyEntry>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          if (entries.isEmpty) {
            return const Center(child: Text('아직 눈바디 기록이 없습니다.'));
          }
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: InkWell(
                  onTap: () async {
                    final refresh = AppScope.refreshOf(context);
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            EyeBodyCapturePage(recordedOn: entry.recordedOn),
                      ),
                    );
                    if (!mounted) return;
                    refresh();
                    await _reload();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.recordedOn,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(child: _thumb(entry.frontImagePath, '정면')),
                            const SizedBox(width: 8),
                            Expanded(child: _thumb(entry.sideImagePath, '측면')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '체중 ${formatNumber(entry.weightKg ?? entry.inbody?.weightKg)} kg · 골격근 ${formatNumber(entry.inbody?.skeletalMuscleKg)} kg · 체지방 ${formatNumber(entry.inbody?.bodyFatPercent)} % · 내장지방 ${formatNumber(entry.inbody?.visceralFat)}',
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _thumb(String? path, String label) {
    if (path == null || !File(path).existsSync()) {
      return Container(
        height: 100,
        alignment: Alignment.center,
        color: Colors.black12,
        child: Text('$label 없음'),
      );
    }
    return Image.file(File(path), height: 100, fit: BoxFit.cover);
  }
}
