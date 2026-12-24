import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';
import 'meal_capture_page.dart';
import 'meal_edit_page.dart';

class MealListPage extends StatefulWidget {
  const MealListPage({super.key});

  @override
  State<MealListPage> createState() => _MealListPageState();
}

class _MealListPageState extends State<MealListPage> {
  Future<List<Meal>>? _future;
  int _tick = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = context.dependOnInheritedWidgetOfExactType<AppScope>()!.refreshTick;
    if (_tick != tick) {
      _tick = tick;
      _future = AppScope.of(context).meals.listRecent();
    }
  }

  Future<void> _reload() async {
    setState(() {
      _future = AppScope.of(context).meals.listRecent();
    });
    await _future;
  }

  Future<void> _openCapture() async {
    final refresh = AppScope.refreshOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MealCapturePage()),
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
        child: FutureBuilder<List<Meal>>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final meals = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                const PageIntro(
                  title: '식단',
                  subtitle: '사진이나 캡처로 기록하고 숫자를 고친 뒤 저장합니다.',
                ),
                if (meals.isEmpty)
                  const EmptyHint(text: '아직 식단 기록이 없습니다.')
                else
                  ...meals.map((meal) {
                    final names =
                        meal.items.map((item) => item.menuName).join(', ');
                    final kcal = meal.items.fold<double>(
                      0,
                      (sum, item) => sum + (item.kcal ?? 0),
                    );
                    return RecordTile(
                      title: names.isEmpty ? '메뉴 없음' : names,
                      subtitle:
                          '${AppDateTime.formatDateTime(meal.eatenAt)} · ${formatNumber(kcal)} kcal',
                      leading: const IconBlob(icon: Icons.restaurant_outlined),
                      onTap: () async {
                        final refresh = AppScope.refreshOf(context);
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MealEditPage(mealId: meal.id),
                          ),
                        );
                        if (!mounted) return;
                        refresh();
                        await _reload();
                      },
                      onDelete: () async {
                        final services = AppScope.of(context);
                        final refresh = AppScope.refreshOf(context);
                        await services.meals.delete(meal.id!);
                        if (meal.imagePath != null) {
                          await services.files.deleteIfExists(meal.imagePath);
                        }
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
