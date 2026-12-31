import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';

class PetRegistrationScreen extends StatefulWidget {
  const PetRegistrationScreen({
    super.key,
    required this.onPetSaved,
    this.initialPet,
    this.onBack,
  });

  final ValueChanged<PetProfile> onPetSaved;
  final PetProfile? initialPet;
  final VoidCallback? onBack;

  @override
  State<PetRegistrationScreen> createState() => _PetRegistrationScreenState();
}

class _PetRegistrationScreenState extends State<PetRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late PetType _selectedType;
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _breedController;
  late final TextEditingController _weightController;
  late String _gender;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;
    _selectedType = pet?.type ?? PetType.dog;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _ageController = TextEditingController(text: pet?.age ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _weightController = TextEditingController(
      text: pet != null ? pet.weightKg.toString() : '',
    );
    _gender = pet?.gender ?? 'Male';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final weight = double.tryParse(_weightController.text.trim()) ?? 0;
    widget.onPetSaved(
      PetProfile(
        type: _selectedType,
        name: _nameController.text.trim(),
        age: _ageController.text.trim(),
        breed: _breedController.text.trim(),
        gender: _gender,
        weightKg: weight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        title: const Text('Register Your Pet'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Choose pet type',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _PetTypeOption(
                        label: 'Dog',
                        icon: Icons.pets_rounded,
                        selected: _selectedType == PetType.dog,
                        onTap: () => setState(() => _selectedType = PetType.dog),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PetTypeOption(
                        label: 'Cat',
                        icon: Icons.favorite_rounded,
                        selected: _selectedType == PetType.cat,
                        onTap: () => setState(() => _selectedType = PetType.cat),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Pet Name',
                    hintText: 'Buddy / Luna',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                  ),
                  validator: (v) =>
                      (v?.trim() ?? '').isEmpty ? 'Enter your pet\'s name' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          hintText: '2 years',
                          prefixIcon: Icon(Icons.cake_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                          ),
                        ),
                        validator: (v) =>
                            (v?.trim() ?? '').isEmpty ? 'Enter age' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                          hintText: '12.5',
                          prefixIcon: Icon(Icons.monitor_weight_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                          ),
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Enter valid kg';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _breedController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Breed',
                    hintText: _selectedType == PetType.dog
                        ? 'Golden Retriever'
                        : 'British Shorthair',
                    prefixIcon: const Icon(Icons.category_outlined),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                  ),
                  validator: (v) =>
                      (v?.trim() ?? '').isEmpty ? 'Enter breed' : null,
                ),
                const SizedBox(height: 20),
                Text(
                  'Gender',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Male',
                      label: Text('Male'),
                      icon: Icon(Icons.male_rounded),
                    ),
                    ButtonSegment(
                      value: 'Female',
                      label: Text('Female'),
                      icon: Icon(Icons.female_rounded),
                    ),
                  ],
                  selected: {_gender},
                  onSelectionChanged: (selection) {
                    setState(() => _gender = selection.first);
                  },
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Save Pet Profile',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You can update your pet\'s weight and details anytime.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PetTypeOption extends StatelessWidget {
  const _PetTypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
