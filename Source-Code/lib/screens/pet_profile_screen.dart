import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';

class PetProfileScreen extends StatelessWidget {
  const PetProfileScreen({
    super.key,
    required this.pet,
    required this.onEditPet,
    this.pets = const [],
    this.activePetIndex = 0,
    this.onSelectPet,
    this.onAddPet,
    this.onDeletePet,
  });

  final PetProfile pet;
  final VoidCallback onEditPet;
  final List<PetProfile> pets;
  final int activePetIndex;
  final ValueChanged<int>? onSelectPet;
  final VoidCallback? onAddPet;
  final ValueChanged<int>? onDeletePet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Profile'),
        actions: [
          if (onAddPet != null)
            IconButton(
              onPressed: onAddPet,
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Add New Pet',
            ),
          IconButton(
            onPressed: onEditPet,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Pet Details',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          if (pets.isNotEmpty) ...[
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: pets.length + (onAddPet != null ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == pets.length) {
                    return ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Pet'),
                      onPressed: onAddPet,
                    );
                  }
                  final item = pets[index];
                  final selected = index == activePetIndex;
                  return ChoiceChip(
                    avatar: Icon(
                      item.type == PetType.dog
                          ? Icons.pets_rounded
                          : Icons.favorite_rounded,
                      size: 16,
                    ),
                    label: Text(item.name),
                    selected: selected,
                    onSelected: (_) => onSelectPet?.call(index),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],
          // Pet Image Hero Card
          Container(
            height: 230,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  pet.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        pet.type == PetType.dog
                            ? Icons.pets_rounded
                            : Icons.favorite_rounded,
                        size: 72,
                        color: scheme.primary,
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pet.speciesLabel} • ${pet.breed}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Weight Details Highlight Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.monitor_weight_rounded,
                      color: scheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Weight',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pet.weightKg.toStringAsFixed(1)} kg',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: const Text('Healthy'),
                    backgroundColor: const Color(0xFFE8F5E9),
                    labelStyle: const TextStyle(
                      color: Color(0xFF2E7D32),
                      fontWeight: FontWeight.w700,
                    ),
                    side: BorderSide.none,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Pet Details Grid
          Row(
            children: [
              Expanded(
                child: _DetailTile(
                  icon: Icons.cake_outlined,
                  label: 'Age',
                  value: pet.age,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DetailTile(
                  icon: pet.gender == 'Male'
                      ? Icons.male_rounded
                      : Icons.female_rounded,
                  label: 'Gender',
                  value: pet.gender,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DetailTile(
                  icon: Icons.pets_rounded,
                  label: 'Species',
                  value: pet.speciesLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DetailTile(
                  icon: Icons.category_outlined,
                  label: 'Breed',
                  value: pet.breed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onEditPet,
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit Pet Profile'),
          ),
          if (onDeletePet != null && pets.length > 1) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => onDeletePet!(activePetIndex),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error),
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text('Remove ${pet.name}'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(height: 10),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
