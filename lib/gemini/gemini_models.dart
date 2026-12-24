class GeminiMealItem {
  GeminiMealItem({
    required this.menuName,
    this.kcal,
    this.netCarbG,
    this.proteinG,
    this.fatG,
    this.sugarG,
    this.sodiumMg,
  });

  final String menuName;
  final double? kcal;
  final double? netCarbG;
  final double? proteinG;
  final double? fatG;
  final double? sugarG;
  final double? sodiumMg;
}

class GeminiMealResult {
  GeminiMealResult({required this.items, required this.rawJson});

  final List<GeminiMealItem> items;
  final String rawJson;
}

class GeminiInbodyResult {
  GeminiInbodyResult({
    this.weightKg,
    this.skeletalMuscleKg,
    this.bodyFatPercent,
    this.visceralFat,
    required this.rawJson,
  });

  final double? weightKg;
  final double? skeletalMuscleKg;
  final double? bodyFatPercent;
  final double? visceralFat;
  final String rawJson;
}
