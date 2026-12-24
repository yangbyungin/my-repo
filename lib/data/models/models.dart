class AppSettings {
  AppSettings({
    required this.geminiApiKey,
    required this.geminiModel,
  });

  final String? geminiApiKey;
  final String? geminiModel;

  bool get hasGeminiKey =>
      geminiApiKey != null && geminiApiKey!.trim().isNotEmpty;
}

class NutritionGoals {
  NutritionGoals({
    required this.kcal,
    required this.netCarbG,
    required this.proteinG,
    required this.fatG,
    this.sugarG,
    this.sodiumMg,
  });

  final double kcal;
  final double netCarbG;
  final double proteinG;
  final double fatG;
  final double? sugarG;
  final double? sodiumMg;

  NutritionGoals copyWith({
    double? kcal,
    double? netCarbG,
    double? proteinG,
    double? fatG,
    double? sugarG,
    double? sodiumMg,
  }) {
    return NutritionGoals(
      kcal: kcal ?? this.kcal,
      netCarbG: netCarbG ?? this.netCarbG,
      proteinG: proteinG ?? this.proteinG,
      fatG: fatG ?? this.fatG,
      sugarG: sugarG ?? this.sugarG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
    );
  }
}

class MealItem {
  MealItem({
    this.id,
    this.mealId,
    required this.menuName,
    this.kcal,
    this.netCarbG,
    this.proteinG,
    this.fatG,
    this.sugarG,
    this.sodiumMg,
    this.sortOrder = 0,
    this.userEdited = false,
  });

  final int? id;
  final int? mealId;
  final String menuName;
  final double? kcal;
  final double? netCarbG;
  final double? proteinG;
  final double? fatG;
  final double? sugarG;
  final double? sodiumMg;
  final int sortOrder;
  final bool userEdited;

  MealItem copyWith({
    int? id,
    int? mealId,
    String? menuName,
    double? kcal,
    double? netCarbG,
    double? proteinG,
    double? fatG,
    double? sugarG,
    double? sodiumMg,
    int? sortOrder,
    bool? userEdited,
  }) {
    return MealItem(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      menuName: menuName ?? this.menuName,
      kcal: kcal ?? this.kcal,
      netCarbG: netCarbG ?? this.netCarbG,
      proteinG: proteinG ?? this.proteinG,
      fatG: fatG ?? this.fatG,
      sugarG: sugarG ?? this.sugarG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      sortOrder: sortOrder ?? this.sortOrder,
      userEdited: userEdited ?? this.userEdited,
    );
  }
}

class Meal {
  Meal({
    this.id,
    required this.eatenAt,
    required this.source,
    this.imagePath,
    this.geminiRawJson,
    this.note,
    this.items = const [],
  });

  final int? id;
  final DateTime eatenAt;
  final String source;
  final String? imagePath;
  final String? geminiRawJson;
  final String? note;
  final List<MealItem> items;
}

class MounjaroDose {
  MounjaroDose({
    this.id,
    required this.dosedAt,
    this.site,
    this.doseAmount,
    this.doseUnit,
    this.note,
  });

  final int? id;
  final DateTime dosedAt;
  final String? site;
  final double? doseAmount;
  final String? doseUnit;
  final String? note;
}

class InbodyRecord {
  InbodyRecord({
    this.id,
    required this.measuredAt,
    this.weightKg,
    this.skeletalMuscleKg,
    this.bodyFatPercent,
    this.visceralFat,
    required this.source,
    this.imagePath,
    this.geminiRawJson,
    this.note,
  });

  final int? id;
  final DateTime measuredAt;
  final double? weightKg;
  final double? skeletalMuscleKg;
  final double? bodyFatPercent;
  final double? visceralFat;
  final String source;
  final String? imagePath;
  final String? geminiRawJson;
  final String? note;
}

class EyeBodyEntry {
  EyeBodyEntry({
    this.id,
    required this.recordedOn,
    this.frontImagePath,
    this.sideImagePath,
    this.inbodyRecordId,
    this.weightKg,
    this.note,
    this.inbody,
  });

  final int? id;
  final String recordedOn;
  final String? frontImagePath;
  final String? sideImagePath;
  final int? inbodyRecordId;
  final double? weightKg;
  final String? note;
  final InbodyRecord? inbody;
}

class ConditionLog {
  ConditionLog({
    this.id,
    required this.loggedAt,
    this.bloating,
    this.gas,
    this.bowelMovement,
    this.note,
  });

  final int? id;
  final DateTime loggedAt;
  final bool? bloating;
  final bool? gas;
  final bool? bowelMovement;
  final String? note;
}

class Supplement {
  Supplement({
    this.id,
    required this.name,
    this.doseText,
    this.isActive = true,
    this.sortOrder = 0,
  });

  final int? id;
  final String name;
  final String? doseText;
  final bool isActive;
  final int sortOrder;
}

class SupplementTimeSlot {
  SupplementTimeSlot({
    this.id,
    required this.label,
    this.sortOrder = 0,
  });

  final int? id;
  final String label;
  final int sortOrder;
}

class SupplementCheck {
  SupplementCheck({
    this.id,
    required this.supplementId,
    required this.timeSlotId,
    required this.checkedOn,
    required this.taken,
    this.checkedAt,
  });

  final int? id;
  final int supplementId;
  final int timeSlotId;
  final String checkedOn;
  final bool taken;
  final DateTime? checkedAt;
}

class DailyIntake {
  DailyIntake({
    required this.kcal,
    required this.netCarbG,
    required this.proteinG,
    required this.fatG,
  });

  final double kcal;
  final double netCarbG;
  final double proteinG;
  final double fatG;
}

class MounjaroTimerState {
  MounjaroTimerState({
    required this.hasRecord,
    this.dose,
    this.elapsed,
    this.inPeakWindow = false,
  });

  final bool hasRecord;
  final MounjaroDose? dose;
  final Duration? elapsed;
  final bool inPeakWindow;
}
