import '../../data/models/models.dart';
import '../../data/repositories/meal_repository.dart';

class DailyIntakeService {
  DailyIntakeService(this._meals);

  final MealRepository _meals;

  Future<DailyIntake> today([DateTime? now]) async {
    final items = await _meals.itemsOn(now ?? DateTime.now());
    return sum(items);
  }

  DailyIntake sum(List<MealItem> items) {
    double add(double current, double? value) => current + (value ?? 0);
    var kcal = 0.0;
    var netCarb = 0.0;
    var protein = 0.0;
    var fat = 0.0;
    for (final item in items) {
      kcal = add(kcal, item.kcal);
      netCarb = add(netCarb, item.netCarbG);
      protein = add(protein, item.proteinG);
      fat = add(fat, item.fatG);
    }
    return DailyIntake(
      kcal: kcal,
      netCarbG: netCarb,
      proteinG: protein,
      fatG: fat,
    );
  }
}
