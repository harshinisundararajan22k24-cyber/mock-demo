import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';
import 'pet_profile_screen.dart';

class PetSearchScreen extends StatefulWidget {
  const PetSearchScreen({
    super.key,
    required this.pets,
    required this.onSelectPet,
  });

  final List<PetProfile> pets;
  final ValueChanged<PetProfile> onSelectPet;

  @override
  State<PetSearchScreen> createState() => _PetSearchScreenState();
}

class _PetSearchScreenState extends State<PetSearchScreen> {
  final _searchController = TextEditingController();
  PetType? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PetProfile> get _filteredPets {
    final query = _searchController.text.trim().toLowerCase();
    return widget.pets.where((pet) {
      if (_selectedCategory != null && pet.type != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return pet.name.toLowerCase().contains(query) ||
          pet.breed.toLowerCase().contains(query) ||
          pet.speciesLabel.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final results = _filteredPets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Pets'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search by name, breed, or category...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Dogs'),
                      avatar: const Icon(Icons.pets_rounded, size: 16),
                      selected: _selectedCategory == PetType.dog,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = PetType.dog),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Cats'),
                      avatar: const Icon(Icons.favorite_rounded, size: 16),
                      selected: _selectedCategory == PetType.cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = PetType.cat),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 56,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No matching pets found',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Try searching another name, breed, or category.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final pet = results[index];
                      return Card(
                        child: ListTile(
                          onTap: () {
                            widget.onSelectPet(pet);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PetProfileScreen(
                                  pet: pet,
                                  onEditPet: () => Navigator.of(context).pop(),
                                ),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            radius: 26,
                            backgroundColor: scheme.primaryContainer,
                            child: Icon(
                              pet.type == PetType.dog
                                  ? Icons.pets_rounded
                                  : Icons.favorite_rounded,
                              color: scheme.primary,
                            ),
                          ),
                          title: Text(
                            pet.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${pet.speciesLabel} • ${pet.breed} • ${pet.age}',
                          ),
                          trailing: Text(
                            '${pet.weightKg.toStringAsFixed(1)} kg',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
