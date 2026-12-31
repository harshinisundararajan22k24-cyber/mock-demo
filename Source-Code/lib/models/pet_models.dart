enum PetType { dog, cat }

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;
}

class PetProfile {
  const PetProfile({
    required this.type,
    required this.name,
    required this.age,
    required this.breed,
    required this.gender,
    required this.weightKg,
  });

  final PetType type;
  final String name;
  final String age;
  final String breed;
  final String gender;
  final double weightKg;

  String get speciesLabel => type == PetType.dog ? 'Dog' : 'Cat';

  String get imageUrl => type == PetType.dog
      ? 'https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=800&q=80'
      : 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=800&q=80';
}
