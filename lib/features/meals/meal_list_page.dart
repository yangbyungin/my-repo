import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('식단')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final refresh = AppScope.refreshOf(context);
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MealCapturePage()),
          );
          if (!mounted) return;
          refresh();
          await _reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('기록'),
      ),
      body: FutureBuilder<List<Meal>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final meals = snapshot.data!;
          if (meals.isEmpty) {
            return const Center(child: Text('아직 식단 기록이 없습니다.'));
          }
          return ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              final names = meal.items.map((item) => item.menuName).join(', ');
              final kcal = meal.items.fold<double>(
                0,
                (sum, item) => sum + (item.kcal ?? 0),
              );
              return ListTile(
                title: Text(names.isEmpty ? '메뉴 없음' : names),
                subtitle: Text(
                  '${AppDateTime.formatDateTime(meal.eatenAt)} · ${formatNumber(kcal)} kcal',
                ),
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
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
