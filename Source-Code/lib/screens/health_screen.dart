import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';
import 'vet_appointment_screen.dart';

class WeightEntry {
  const WeightEntry({
    required this.label,
    required this.weightKg,
  });

  final String label;
  final double weightKg;
}

class _FeedingReminder {
  _FeedingReminder({
    required this.title,
    required this.time,
    required this.enabled,
  });

  final String title;
  final String time;
  bool enabled;
}

class _VaccinationRecord {
  _VaccinationRecord({
    required this.name,
    required this.dueDate,
    required this.completed,
    required this.reminderEnabled,
  });

  final String name;
  final String dueDate;
  bool completed;
  bool reminderEnabled;
}

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key, required this.pet});

  final PetProfile pet;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final _weightController = TextEditingController();
  late List<WeightEntry> _entries;
  PetType _recSpecies = PetType.dog;
  final Map<String, int> _waterIntakeMlByPet = {};

  int get _currentWaterMl => _waterIntakeMlByPet[widget.pet.name] ?? 0;

  int get _dailyWaterGoalMl => (widget.pet.weightKg * 55).round().clamp(150, 5000);

  void _addWater(int ml) {
    setState(() {
      _waterIntakeMlByPet[widget.pet.name] = _currentWaterMl + ml;
    });
  }

  void _resetWater() {
    setState(() {
      _waterIntakeMlByPet[widget.pet.name] = 0;
    });
  }

  final List<_FeedingReminder> _reminders = [
    _FeedingReminder(title: 'Morning Breakfast', time: '8:00 AM', enabled: true),
    _FeedingReminder(title: 'Afternoon Lunch', time: '1:00 PM', enabled: true),
    _FeedingReminder(title: 'Evening Dinner', time: '7:00 PM', enabled: false),
  ];

  final List<_VaccinationRecord> _vaccinations = [
    _VaccinationRecord(
      name: 'Rabies Booster',
      dueDate: 'Jan 18, 2027',
      completed: false,
      reminderEnabled: true,
    ),
    _VaccinationRecord(
      name: 'Annual Core Vaccine',
      dueDate: 'Mar 04, 2027',
      completed: false,
      reminderEnabled: true,
    ),
    _VaccinationRecord(
      name: 'Deworming Dose',
      dueDate: 'Dec 10, 2026',
      completed: true,
      reminderEnabled: false,
    ),
  ];

  Future<void> _showAddVaccinationDialog() async {
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Vaccination'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Vaccine Name',
                hintText: 'e.g. Bordetella',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: 'Due Date',
                hintText: 'e.g. Feb 15, 2027',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final date = dateController.text.trim();
              if (name.isNotEmpty && date.isNotEmpty) {
                setState(() {
                  _vaccinations.insert(
                    0,
                    _VaccinationRecord(
                      name: name,
                      dueDate: date,
                      completed: false,
                      reminderEnabled: true,
                    ),
                  );
                });
              }
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    dateController.dispose();
  }

  @override
  void initState() {
    super.initState();
    final base = widget.pet.weightKg;
    _recSpecies = widget.pet.type;
    _entries = [
      WeightEntry(label: 'W1', weightKg: (base - 0.6).clamp(0.5, 120)),
      WeightEntry(label: 'W2', weightKg: (base - 0.4).clamp(0.5, 120)),
      WeightEntry(label: 'W3', weightKg: (base - 0.2).clamp(0.5, 120)),
      WeightEntry(label: 'W4', weightKg: base),
    ];
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _addWeightEntry() {
    final value = double.tryParse(_weightController.text.trim());
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid weight in kg.')),
      );
      return;
    }
    setState(() {
      _entries.add(
        WeightEntry(label: 'W${_entries.length + 1}', weightKg: value),
      );
      _weightController.clear();
    });
    FocusScope.of(context).unfocus();
  }

  double get _weightChangePercent {
    if (_entries.length < 2) return 0;
    final first = _entries.first.weightKg;
    final last = _entries.last.weightKg;
    if (first <= 0) return 0;
    return ((last - first) / first) * 100;
  }

  bool get _needsObesityAlert => _weightChangePercent >= 5.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final changePct = _weightChangePercent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health & Weight'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // 5. Obesity Prevention Alert Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _needsObesityAlert
                  ? const Color(0xFFFFEBEE)
                  : const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _needsObesityAlert
                    ? const Color(0xFFEF9A9A)
                    : const Color(0xFFA5D6A7),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _needsObesityAlert
                      ? Icons.warning_amber_rounded
                      : Icons.verified_rounded,
                  color: _needsObesityAlert
                      ? const Color(0xFFC62828)
                      : const Color(0xFF2E7D32),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _needsObesityAlert
                            ? 'Obesity Prevention Alert'
                            : 'Weight Trend Looks Healthy',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _needsObesityAlert
                              ? const Color(0xFFC62828)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _needsObesityAlert
                            ? '${widget.pet.name} gained ${changePct.toStringAsFixed(1)}% recently. Review portion sizes and increase daily activity.'
                            : 'Recent change: ${changePct >= 0 ? '+' : ''}${changePct.toStringAsFixed(1)}%. Keep up the balanced meals!',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 1 & 2. Weight Tracking & Progress Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Weight Progress',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${_entries.last.weightKg.toStringAsFixed(1)} kg',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 170,
                    child: CustomPaint(
                      painter: _WeightChartPainter(
                        entries: _entries,
                        lineColor: scheme.primary,
                        gridColor: scheme.outlineVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Log weight (kg)',
                            hintText: 'e.g. 25.0',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(12),
                              ),
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: _addWeightEntry,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(84, 48),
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

          // 2b. Daily Water Intake Tracker
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Water Intake (${widget.pet.name})',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _resetWater,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_currentWaterMl / $_dailyWaterGoalMl ml',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                      Text(
                        '${((_currentWaterMl / _dailyWaterGoalMl) * 100).clamp(0, 100).round()}%',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (_currentWaterMl / _dailyWaterGoalMl).clamp(0, 1),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('+50 ml'),
                        onPressed: () => _addWater(50),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('+100 ml'),
                        onPressed: () => _addWater(100),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.add_rounded, size: 16),
                        label: const Text('+250 ml'),
                        onPressed: () => _addWater(250),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 3. Feeding Reminders
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Feeding Reminders',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Reminder alert: Time to feed ${widget.pet.name}!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                label: const Text('Test Alert'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ..._reminders.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: SwitchListTile(
                  value: r.enabled,
                  onChanged: (val) => setState(() => r.enabled = val),
                  secondary: CircleAvatar(
                    backgroundColor: r.enabled
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.alarm_rounded,
                      color: r.enabled
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    r.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(r.time),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3b. Vaccination Records & Reminders
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Vaccination Reminders',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextButton.icon(
                onPressed: _showAddVaccinationDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ..._vaccinations.map(
            (v) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: v.completed
                        ? const Color(0xFFE8F5E9)
                        : scheme.primaryContainer,
                    child: Icon(
                      v.completed
                          ? Icons.verified_rounded
                          : Icons.vaccines_outlined,
                      color: v.completed
                          ? const Color(0xFF2E7D32)
                          : scheme.primary,
                    ),
                  ),
                  title: Text(
                    v.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    v.completed
                        ? 'Completed • ${v.dueDate}'
                        : 'Due: ${v.dueDate}',
                  ),
                  trailing: Switch(
                    value: v.reminderEnabled,
                    onChanged: (val) {
                      setState(() => v.reminderEnabled = val);
                      if (val) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Reminder set for ${v.name} (${v.dueDate})',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  onTap: () {
                    setState(() => v.completed = !v.completed);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Healthy Food Recommendations
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.local_hospital_rounded,
                  color: scheme.primary,
                ),
              ),
              title: const Text(
                'Veterinary Appointments',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Book visits and view appointment history'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VetAppointmentScreen(pet: widget.pet),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Healthy Food Recommendations',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<PetType>(
            segments: const [
              ButtonSegment(
                value: PetType.dog,
                label: Text('Dogs'),
                icon: Icon(Icons.pets_rounded),
              ),
              ButtonSegment(
                value: PetType.cat,
                label: Text('Cats'),
                icon: Icon(Icons.favorite_rounded),
              ),
            ],
            selected: {_recSpecies},
            onSelectionChanged: (s) => setState(() => _recSpecies = s.first),
          ),
          const SizedBox(height: 12),
          if (_recSpecies == PetType.dog) ...const [
            _RecommendationCard(
              title: 'Boiled Lean Chicken & Rice',
              benefit: 'High protein, gentle on digestion, great for energy.',
              icon: Icons.eco_rounded,
            ),
            SizedBox(height: 8),
            _RecommendationCard(
              title: 'Steamed Pumpkin & Carrots',
              benefit: 'Rich in fiber and vitamins to support gut health.',
              icon: Icons.spa_rounded,
            ),
            SizedBox(height: 8),
            _RecommendationCard(
              title: 'Salmon & Omega-3 Mix',
              benefit: 'Promotes a shiny coat, healthy skin, and strong joints.',
              icon: Icons.water_rounded,
            ),
          ] else ...const [
            _RecommendationCard(
              title: 'Tuna & Broth Hydration Bowl',
              benefit: 'Boosts daily water intake and supports kidney health.',
              icon: Icons.water_drop_rounded,
            ),
            SizedBox(height: 8),
            _RecommendationCard(
              title: 'Finely Shredded Turkey',
              benefit: 'Lean taurine-rich protein ideal for muscle maintenance.',
              icon: Icons.eco_rounded,
            ),
            SizedBox(height: 8),
            _RecommendationCard(
              title: 'Low-Calorie Indoor Wet Food',
              benefit: 'Helps prevent weight gain in less active indoor cats.',
              icon: Icons.monitor_heart_outlined,
            ),
          ],
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.title,
    required this.benefit,
    required this.icon,
  });

  final String title;
  final String benefit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          child: Icon(icon, color: scheme.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(benefit),
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  _WeightChartPainter({
    required this.entries,
    required this.lineColor,
    required this.gridColor,
  });

  final List<WeightEntry> entries;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;

    const leftPad = 36.0;
    const bottomPad = 24.0;
    const topPad = 12.0;
    const rightPad = 12.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;

    final weights = entries.map((e) => e.weightKg).toList();
    final minW = weights.reduce(math.min) - 0.5;
    final maxW = weights.reduce(math.max) + 0.5;
    final range = (maxW - minW).abs() < 0.1 ? 1.0 : (maxW - minW);

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    // Horizontal grid lines + labels
    const steps = 3;
    for (int i = 0; i <= steps; i++) {
      final y = topPad + (chartHeight * i / steps);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final value = maxW - (range * i / steps);
      final tp = TextPainter(
        text: TextSpan(
          text: value.toStringAsFixed(1),
          style: const TextStyle(fontSize: 10, color: Color(0xFF666666)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final points = <Offset>[];
    for (int i = 0; i < entries.length; i++) {
      final dx = entries.length == 1
          ? leftPad + chartWidth / 2
          : leftPad + (chartWidth * i / (entries.length - 1));
      final normalized = (entries[i].weightKg - minW) / range;
      final dy = topPad + chartHeight - (normalized * chartHeight);
      points.add(Offset(dx, dy));

      final xLabel = TextPainter(
        text: TextSpan(
          text: entries[i].label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF666666)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      xLabel.paint(
        canvas,
        Offset(dx - xLabel.width / 2, size.height - bottomPad + 6),
      );
    }

    // Fill area under line
    final fillPath = Path()..moveTo(points.first.dx, topPad + chartHeight);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(points.last.dx, topPad + chartHeight);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTWH(leftPad, topPad, chartWidth, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    // Line stroke
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    // Dots
    final dotFill = Paint()..color = Colors.white;
    final dotStroke = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (final p in points) {
      canvas.drawCircle(p, 5, dotFill);
      canvas.drawCircle(p, 5, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) {
    return oldDelegate.entries != entries || oldDelegate.lineColor != lineColor;
  }
}
