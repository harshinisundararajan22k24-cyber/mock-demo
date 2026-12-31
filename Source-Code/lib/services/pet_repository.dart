import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pet_models.dart';

/// Repository for storing user details, pet profiles, meal plans,
/// calorie records, and weight history.
///
/// Uses `SharedPreferences` locally out of the box so the app runs offline
/// without requiring Firebase credentials. To switch to Cloud Firestore:
/// 1. Run `flutterfire configure` to generate `firebase_options.dart`.
/// 2. Add `firebase_core` and `cloud_firestore` to `pubspec.yaml`.
/// 3. Replace the read/write helpers below with Firestore collection calls:
///    - `users/{uid}`
///    - `users/{uid}/pets/{petId}`
///    - `users/{uid}/mealPlans/{date}`
///    - `users/{uid}/calorieRecords/{id}`
///    - `users/{uid}/weightHistory/{id}`
class PetRepository {
  static const _userKey = 'pac_user_profile';
  static const _petKey = 'pac_pet_profile';
  static const _mealPlanKey = 'pac_meal_plan';
  static const _calorieRecordsKey = 'pac_calorie_records';
  static const _weightHistoryKey = 'pac_weight_history';

  Future<void> saveUserProfile(UserProfile user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _userKey,
      jsonEncode({'name': user.name, 'email': user.email}),
    );
  }

  Future<UserProfile?> loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfile(
      name: map['name'] as String? ?? 'Pet Parent',
      email: map['email'] as String? ?? '',
    );
  }

  Future<void> savePetProfile(PetProfile pet) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _petKey,
      jsonEncode({
        'type': pet.type.name,
        'name': pet.name,
        'age': pet.age,
        'breed': pet.breed,
        'gender': pet.gender,
        'weightKg': pet.weightKg,
      }),
    );
  }

  Future<PetProfile?> loadPetProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_petKey);
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final typeName = map['type'] as String? ?? 'dog';
    return PetProfile(
      type: typeName == 'cat' ? PetType.cat : PetType.dog,
      name: map['name'] as String? ?? 'Buddy',
      age: map['age'] as String? ?? '2 years',
      breed: map['breed'] as String? ?? 'Golden Retriever',
      gender: map['gender'] as String? ?? 'Male',
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 24.5,
    );
  }

  Future<void> saveMealPlan(Map<String, dynamic> plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealPlanKey, jsonEncode(plan));
  }

  Future<Map<String, dynamic>?> loadMealPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mealPlanKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> addCalorieRecord(Map<String, dynamic> record) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_calorieRecordsKey) ?? <String>[];
    existing.add(jsonEncode(record));
    await prefs.setStringList(_calorieRecordsKey, existing);
  }

  Future<void> saveWeightHistory(List<Map<String, dynamic>> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = entries.map(jsonEncode).toList();
    await prefs.setStringList(_weightHistoryKey, encoded);
  }

  Future<List<Map<String, dynamic>>> loadWeightHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_weightHistoryKey) ?? <String>[];
    return rawList
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_petKey);
    await prefs.remove(_mealPlanKey);
    await prefs.remove(_calorieRecordsKey);
    await prefs.remove(_weightHistoryKey);
  }
}
