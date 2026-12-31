import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/food_models.dart';
import 'package:rainwater_calculator/models/pet_models.dart';

void main() {
  testWidgets('Splash screen shows Pet and Animal Care branding',
      (tester) async {
    await tester.pumpWidget(const PetCareApp());
    expect(find.text('Pet and Animal Care'), findsOneWidget);
    expect(find.text('Healthy paws. Happy homes.'), findsOneWidget);
  });

  group('CalorieCalculator', () {
    test('calculates RER accurately', () {
      final rer = CalorieCalculator.calculateRer(10);
      expect(rer, closeTo(393.6, 1.0));
    });

    test('returns 0 RER for non-positive weight', () {
      expect(CalorieCalculator.calculateRer(0), 0);
      expect(CalorieCalculator.calculateRer(-5), 0);
    });

    test('calculates daily calories for dogs and cats', () {
      final dogKcal = CalorieCalculator.calculateDailyCalories(
        type: PetType.dog,
        weightKg: 20,
        ageYears: 3,
        activity: ActivityLevel.moderate,
      );
      final catKcal = CalorieCalculator.calculateDailyCalories(
        type: PetType.cat,
        weightKg: 4,
        ageYears: 3,
        activity: ActivityLevel.low,
      );
      expect(dogKcal, greaterThan(catKcal));
      expect(catKcal, closeTo(CalorieCalculator.calculateRer(4) * 1.0, 0.1));
    });

    test('calculates daily food grams from kcal/100g', () {
      final grams = CalorieCalculator.calculateDailyGrams(
        dailyCalories: 365,
        kcalPer100g: 365,
      );
      expect(grams, closeTo(100.0, 0.01));
    });
  });

  test('PetProfile exposes correct species label', () {
    const dog = PetProfile(
      type: PetType.dog,
      name: 'Buddy',
      age: '2 years',
      breed: 'Golden Retriever',
      gender: 'Male',
      weightKg: 24.5,
    );
    const cat = PetProfile(
      type: PetType.cat,
      name: 'Luna',
      age: '1.5 years',
      breed: 'British Shorthair',
      gender: 'Female',
      weightKg: 4.2,
    );
    expect(dog.speciesLabel, 'Dog');
    expect(cat.speciesLabel, 'Cat');
  });
}
