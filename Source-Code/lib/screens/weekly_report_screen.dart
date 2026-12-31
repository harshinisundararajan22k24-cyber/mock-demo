import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';

class _DailyReportRow {
  const _DailyReportRow({
    required this.day,
    required this.calories,
    required this.portionGrams,
    required this.weightKg,
  });

  final String day;
  final int calories;
  final int portionGrams;
  final double weightKg;
}

class WeeklyReportScreen extends StatelessWidget {
  const WeeklyReportScreen({
    super.key,
    required this.pet,
    required this.dailyCalories,
    required this.dailyGrams,
  });

  final PetProfile pet;
  final double dailyCalories;
  final double dailyGrams;

  List<_DailyReportRow> _buildRows() {
    final baseKcal = dailyCalories.round();
    final baseG = dailyGrams.round();
    final baseW = pet.weightKg;
    return [
      _DailyReportRow(day: 'Mon', calories: baseKcal - 20, portionGrams: baseG - 6, weightKg: baseW - 0.1),
      _DailyReportRow(day: 'Tue', calories: baseKcal + 15, portionGrams: baseG + 4, weightKg: baseW - 0.1),
      _DailyReportRow(day: 'Wed', calories: baseKcal, portionGrams: baseG, weightKg: baseW),
      _DailyReportRow(day: 'Thu', calories: baseKcal + 10, portionGrams: baseG + 3, weightKg: baseW),
      _DailyReportRow(day: 'Fri', calories: baseKcal - 10, portionGrams: baseG - 3, weightKg: baseW),
      _DailyReportRow(day: 'Sat', calories: baseKcal + 30, portionGrams: baseG + 8, weightKg: baseW + 0.1),
      _DailyReportRow(day: 'Sun', calories: baseKcal, portionGrams: baseG, weightKg: baseW),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = _buildRows();
    final totalCalories = rows.fold<int>(0, (s, r) => s + r.calories);
    final avgCalories = (totalCalories / rows.length).round();
    final totalGrams = rows.fold<int>(0, (s, r) => s + r.portionGrams);
    final weightChange = rows.last.weightKg - rows.first.weightKg;
    final maxKcal = rows.map((r) => r.calories).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: Text('Weekly Report • ${pet.name}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          // Summary KPI cards
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Avg Calories',
                  value: '$avgCalories',
                  unit: 'kcal/day',
                  icon: Icons.local_fire_department_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Total Food',
                  value: '${(totalGrams / 1000).toStringAsFixed(2)}',
                  unit: 'kg/week',
                  icon: Icons.restaurant_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Weight Δ',
                  value: '${weightChange >= 0 ? '+' : ''}${weightChange.toStringAsFixed(1)}',
                  unit: 'kg',
                  icon: Icons.monitor_weight_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Daily breakdown card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '7-Day Breakdown',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...rows.map((r) {
                    final ratio = maxKcal > 0 ? r.calories / maxKcal : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 38,
                                child: Text(
                                  r.day,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: ratio.clamp(0.0, 1.0),
                                    minHeight: 10,
                                    backgroundColor:
                                        scheme.surfaceContainerHighest,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${r.calories} kcal',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${r.portionGrams} g  •  ${r.weightKg.toStringAsFixed(1)} kg',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
            Text(
              unit,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
