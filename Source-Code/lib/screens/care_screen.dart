import 'package:material_ui/material_ui.dart';

import '../models/food_models.dart';
import '../models/pet_models.dart';
import 'shopping_list_screen.dart';
import 'weekly_report_screen.dart';

class CareScreen extends StatefulWidget {
  const CareScreen({super.key, required this.pet});

  final PetProfile pet;

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  late PetType _type;
  late TextEditingController _weightController;
  late TextEditingController _ageController;
  final TextEditingController _allergyController = TextEditingController();
  final List<String> _allergies = ['Turkey'];
  ActivityLevel _activity = ActivityLevel.moderate;
  FoodCategory? _selectedCategory;
  late PetFoodItem _selectedFood;

  bool _breakfastDone = false;
  bool _lunchDone = false;
  bool _dinnerDone = false;

  @override
  void initState() {
    super.initState();
    _type = widget.pet.type;
    _weightController = TextEditingController(
      text: widget.pet.weightKg.toStringAsFixed(1),
    );
    _ageController = TextEditingController(
      text: _parseAgeYears(widget.pet.age).toStringAsFixed(1),
    );
    _selectedFood = samplePetFoods.first;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _ageController.dispose();
    _allergyController.dispose();
    super.dispose();
  }

  void _addAllergy() {
    final value = _allergyController.text.trim();
    if (value.isEmpty) return;
    if (!_allergies.any((a) => a.toLowerCase() == value.toLowerCase())) {
      setState(() {
        _allergies.add(value);
        _allergyController.clear();
      });
    }
    FocusScope.of(context).unfocus();
  }

  List<String> _matchingAllergens(PetFoodItem food) {
    final haystack = '${food.name} ${food.description}'.toLowerCase();
    return _allergies
        .where((a) => a.trim().isNotEmpty && haystack.contains(a.toLowerCase()))
        .toList();
  }

  double _parseAgeYears(String raw) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(raw);
    if (match == null) return 2.0;
    return double.tryParse(match.group(1)!) ?? 2.0;
  }

  double get _weightKg =>
      double.tryParse(_weightController.text.trim()) ?? widget.pet.weightKg;

  double get _ageYears => double.tryParse(_ageController.text.trim()) ?? 2.0;

  double get _rer => CalorieCalculator.calculateRer(_weightKg);

  double get _multiplier => CalorieCalculator.getMultiplier(
        type: _type,
        ageYears: _ageYears,
        activity: _activity,
      );

  double get _dailyCalories => CalorieCalculator.calculateDailyCalories(
        type: _type,
        weightKg: _weightKg,
        ageYears: _ageYears,
        activity: _activity,
      );

  double get _dailyGrams => CalorieCalculator.calculateDailyGrams(
        dailyCalories: _dailyCalories,
        kcalPer100g: _selectedFood.kcalPer100g,
      );

  List<PetFoodItem> get _filteredFoods {
    if (_selectedCategory == null) return samplePetFoods;
    return samplePetFoods
        .where((f) => f.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calorie & Food Planner'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WeeklyReportScreen(
                    pet: widget.pet,
                    dailyCalories: _dailyCalories,
                    dailyGrams: _dailyGrams,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Weekly Meal Report',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ShoppingListScreen(),
                ),
              );
            },
            icon: const Icon(Icons.shopping_cart_outlined),
            tooltip: 'Shopping List',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // 1. Calorie Calculator Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Daily Calorie Calculator',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<PetType>(
                    segments: const [
                      ButtonSegment(
                        value: PetType.dog,
                        label: Text('Dog'),
                        icon: Icon(Icons.pets_rounded),
                      ),
                      ButtonSegment(
                        value: PetType.cat,
                        label: Text('Cat'),
                        icon: Icon(Icons.favorite_rounded),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) =>
                        setState(() => _type = s.first),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _ageController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Age (years)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            isDense: true,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Activity Level',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ActivityLevel>(
                    segments: const [
                      ButtonSegment(
                        value: ActivityLevel.low,
                        label: Text('Low'),
                      ),
                      ButtonSegment(
                        value: ActivityLevel.moderate,
                        label: Text('Moderate'),
                      ),
                      ButtonSegment(
                        value: ActivityLevel.high,
                        label: Text('High'),
                      ),
                    ],
                    selected: {_activity},
                    onSelectionChanged: (s) =>
                        setState(() => _activity = s.first),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_dailyCalories.round()} kcal / day',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'RER: ${_rer.round()} kcal × ${_multiplier.toStringAsFixed(1)} factor',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 1b. Food Allergy Management
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.health_and_safety_outlined,
                          color: scheme.error),
                      const SizedBox(width: 8),
                      Text(
                        'Food Allergies (${widget.pet.name})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_allergies.isEmpty)
                    Text(
                      'No food allergies recorded.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allergies
                          .map(
                            (allergy) => InputChip(
                              label: Text(allergy),
                              onDeleted: () =>
                                  setState(() => _allergies.remove(allergy)),
                            ),
                          )
                          .toList(),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _allergyController,
                          decoration: const InputDecoration(
                            labelText: 'Add allergy ingredient',
                            hintText: 'e.g. Chicken, Tuna',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            isDense: true,
                          ),
                          onSubmitted: (_) => _addAllergy(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _addAllergy,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(76, 48),
                        ),
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Food List & Portion Calculator
          Text(
            'Food List & Portion',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Dry Food'),
                  selected: _selectedCategory == FoodCategory.dry,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = FoodCategory.dry),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Wet Food'),
                  selected: _selectedCategory == FoodCategory.wet,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = FoodCategory.wet),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Healthy Food'),
                  selected: _selectedCategory == FoodCategory.healthy,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = FoodCategory.healthy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ..._filteredFoods.map((food) {
            final isSelected = food.name == _selectedFood.name;
            final allergens = _matchingAllergens(food);
            final hasAllergy = allergens.isNotEmpty;
            final grams = CalorieCalculator.calculateDailyGrams(
              dailyCalories: _dailyCalories,
              kcalPer100g: food.kcalPer100g,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: hasAllergy
                        ? scheme.error
                        : (isSelected ? scheme.primary : scheme.outlineVariant),
                    width: (isSelected || hasAllergy) ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    setState(() => _selectedFood = food);
                    if (hasAllergy) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: scheme.error,
                          content: Text(
                            'Allergy warning: ${food.name} contains ${allergens.join(', ')}!',
                          ),
                        ),
                      );
                    }
                  },
                  leading: CircleAvatar(
                    backgroundColor: hasAllergy
                        ? const Color(0xFFFFEBEE)
                        : (isSelected
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest),
                    child: Icon(
                      hasAllergy
                          ? Icons.warning_amber_rounded
                          : (food.category == FoodCategory.dry
                              ? Icons.grain_rounded
                              : food.category == FoodCategory.wet
                                  ? Icons.soup_kitchen_rounded
                                  : Icons.eco_rounded),
                      color: hasAllergy
                          ? scheme.error
                          : (isSelected
                              ? scheme.primary
                              : scheme.onSurfaceVariant),
                    ),
                  ),
                  title: Text(
                    food.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    hasAllergy
                        ? '⚠ Contains: ${allergens.join(', ')} • ${food.kcalPer100g.round()} kcal/100g'
                        : '${food.categoryLabel} • ${food.kcalPer100g.round()} kcal/100g • ${food.suitableFor}',
                    style: hasAllergy ? TextStyle(color: scheme.error) : null,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${grams.round()} g',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                          fontSize: 15,
                        ),
                      ),
                      const Text(
                        'per day',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          // 3. Daily Meal Planner (Breakfast, Lunch, Dinner)
          Text(
            'Daily Meal Planner',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Using ${_selectedFood.name} (${_dailyGrams.round()} g/day)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          _MealPlannerTile(
            title: 'Breakfast',
            time: '8:00 AM',
            icon: Icons.wb_sunny_outlined,
            grams: (_dailyGrams * 0.35).round(),
            kcal: (_dailyCalories * 0.35).round(),
            checked: _breakfastDone,
            onChanged: (v) => setState(() => _breakfastDone = v ?? false),
          ),
          const SizedBox(height: 10),
          _MealPlannerTile(
            title: 'Lunch',
            time: '1:00 PM',
            icon: Icons.lunch_dining_outlined,
            grams: (_dailyGrams * 0.30).round(),
            kcal: (_dailyCalories * 0.30).round(),
            checked: _lunchDone,
            onChanged: (v) => setState(() => _lunchDone = v ?? false),
          ),
          const SizedBox(height: 10),
          _MealPlannerTile(
            title: 'Dinner',
            time: '7:00 PM',
            icon: Icons.nightlight_outlined,
            grams: (_dailyGrams * 0.35).round(),
            kcal: (_dailyCalories * 0.35).round(),
            checked: _dinnerDone,
            onChanged: (v) => setState(() => _dinnerDone = v ?? false),
          ),
        ],
      ),
    );
  }
}

class _MealPlannerTile extends StatelessWidget {
  const _MealPlannerTile({
    required this.title,
    required this.time,
    required this.icon,
    required this.grams,
    required this.kcal,
    required this.checked,
    required this.onChanged,
  });

  final String title;
  final String time;
  final IconData icon;
  final int grams;
  final int kcal;
  final bool checked;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: CheckboxListTile(
        value: checked,
        onChanged: onChanged,
        secondary: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(icon, color: scheme.primary),
        ),
        title: Text(
          '$title • $time',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            decoration: checked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('$grams g  •  $kcal kcal'),
      ),
    );
  }
}
