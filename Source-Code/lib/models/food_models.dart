import 'dart:math' as math;

import 'pet_models.dart';

enum ActivityLevel { low, moderate, high }

enum FoodCategory { dry, wet, healthy }

class PetFoodItem {
  const PetFoodItem({
    required this.name,
    required this.category,
    required this.kcalPer100g,
    required this.description,
    required this.suitableFor,
  });

  final String name;
  final FoodCategory category;
  final double kcalPer100g;
  final String description;
  final String suitableFor;

  String get categoryLabel => switch (category) {
        FoodCategory.dry => 'Dry Food',
        FoodCategory.wet => 'Wet Food',
        FoodCategory.healthy => 'Healthy Food',
      };
}

class CalorieCalculator {
  /// Veterinary Resting Energy Requirement: RER = 70 * (weightKg ^ 0.75)
  static double calculateRer(double weightKg) {
    if (weightKg <= 0) return 0;
    return 70 * math.pow(weightKg, 0.75).toDouble();
  }

  /// Suitable Maintenance Energy Requirement multiplier by species, age & activity.
  static double getMultiplier({
    required PetType type,
    required double ageYears,
    required ActivityLevel activity,
  }) {
    if (type == PetType.dog) {
      if (ageYears < 1) return 2.0;
      if (ageYears >= 7) return activity == ActivityLevel.high ? 1.5 : 1.3;
      return switch (activity) {
        ActivityLevel.low => 1.4,
        ActivityLevel.moderate => 1.6,
        ActivityLevel.high => 2.0,
      };
    } else {
      if (ageYears < 1) return 2.5;
      if (ageYears >= 10) return 1.1;
      return switch (activity) {
        ActivityLevel.low => 1.0,
        ActivityLevel.moderate => 1.2,
        ActivityLevel.high => 1.4,
      };
    }
  }

  static double calculateDailyCalories({
    required PetType type,
    required double weightKg,
    required double ageYears,
    required ActivityLevel activity,
  }) {
    return calculateRer(weightKg) *
        getMultiplier(type: type, ageYears: ageYears, activity: activity);
  }

  /// Grams needed per day based on daily calories and food kcal per 100g.
  static double calculateDailyGrams({
    required double dailyCalories,
    required double kcalPer100g,
  }) {
    if (dailyCalories <= 0 || kcalPer100g <= 0) return 0;
    return (dailyCalories / kcalPer100g) * 100;
  }
}

const List<PetFoodItem> samplePetFoods = [
  PetFoodItem(
    name: 'Chicken & Brown Rice Kibble',
    category: FoodCategory.dry,
    kcalPer100g: 365,
    description: 'Balanced crunchy dry food with protein and whole grains.',
    suitableFor: 'Dogs',
  ),
  PetFoodItem(
    name: 'Salmon & Pea Indoor Kibble',
    category: FoodCategory.dry,
    kcalPer100g: 350,
    description: 'Nutrient-dense dry food supporting coat health and digestion.',
    suitableFor: 'Cats',
  ),
  PetFoodItem(
    name: 'Turkey & Vegetable Stew',
    category: FoodCategory.wet,
    kcalPer100g: 98,
    description: 'High-moisture canned wet food rich in lean turkey protein.',
    suitableFor: 'Dogs & Cats',
  ),
  PetFoodItem(
    name: 'Tuna in Broth Pouch',
    category: FoodCategory.wet,
    kcalPer100g: 85,
    description: 'Hydrating wet meal with tender tuna flakes.',
    suitableFor: 'Cats',
  ),
  PetFoodItem(
    name: 'Boiled Chicken & Pumpkin Bowl',
    category: FoodCategory.healthy,
    kcalPer100g: 120,
    description: 'Gentle homemade-style meal great for sensitive stomachs.',
    suitableFor: 'Dogs & Cats',
  ),
  PetFoodItem(
    name: 'Fresh Sardine & Sweet Potato',
    category: FoodCategory.healthy,
    kcalPer100g: 135,
    description: 'Omega-3 rich healthy whole food with natural fiber.',
    suitableFor: 'Dogs',
  ),
];
