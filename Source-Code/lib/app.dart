import 'package:material_ui/material_ui.dart';

import 'models/pet_models.dart';
import 'screens/care_screen.dart';
import 'screens/health_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/pet_profile_screen.dart';
import 'screens/pet_registration_screen.dart';
import 'screens/pet_search_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/pet_repository.dart';
import 'theme/app_theme.dart';

enum _AppFlow { splash, welcome, login, register, petRegistration, dashboard }

class PetCareApp extends StatefulWidget {
  const PetCareApp({super.key});

  @override
  State<PetCareApp> createState() => _PetCareAppState();
}

class _PetCareAppState extends State<PetCareApp> {
  ThemeMode _themeMode = ThemeMode.system;
  final _repository = PetRepository();
  _AppFlow _flow = _AppFlow.splash;
  int _selectedIndex = 0;

  UserProfile _user = const UserProfile(
    name: 'Pet Parent',
    email: 'parent@example.com',
  );
  final List<PetProfile> _pets = [
    const PetProfile(
      type: PetType.dog,
      name: 'Buddy',
      age: '2 years',
      breed: 'Golden Retriever',
      gender: 'Male',
      weightKg: 24.5,
    ),
    const PetProfile(
      type: PetType.cat,
      name: 'Luna',
      age: '1.5 years',
      breed: 'British Shorthair',
      gender: 'Female',
      weightKg: 4.2,
    ),
  ];
  int _activePetIndex = 0;
  bool _editingExistingPet = false;
  bool _addingNewPet = false;

  PetProfile get _pet => _pets[_activePetIndex];

  void _openWelcome() => setState(() => _flow = _AppFlow.welcome);
  void _openLogin() => setState(() => _flow = _AppFlow.login);
  void _openRegister() => setState(() => _flow = _AppFlow.register);

  void _onLoginSuccess(UserProfile user) {
    _repository.saveUserProfile(user);
    setState(() {
      _user = user;
      _flow = _AppFlow.dashboard;
      _selectedIndex = 0;
    });
  }

  void _onRegisterSuccess(UserProfile user) {
    _repository.saveUserProfile(user);
    setState(() {
      _user = user;
      _editingExistingPet = false;
      _flow = _AppFlow.petRegistration;
    });
  }

  void _onPetSaved(PetProfile pet) {
    _repository.savePetProfile(pet);
    setState(() {
      if (_editingExistingPet) {
        _pets[_activePetIndex] = pet;
      } else {
        _pets.add(pet);
        _activePetIndex = _pets.length - 1;
      }
      _flow = _AppFlow.dashboard;
      _selectedIndex = (_editingExistingPet || _addingNewPet) ? 3 : 0;
      _editingExistingPet = false;
      _addingNewPet = false;
    });
  }

  void _onUserUpdated(UserProfile user) {
    _repository.saveUserProfile(user);
    setState(() => _user = user);
  }

  void _openEditPet() {
    setState(() {
      _editingExistingPet = true;
      _addingNewPet = false;
      _flow = _AppFlow.petRegistration;
    });
  }

  void _openAddPet() {
    setState(() {
      _editingExistingPet = false;
      _addingNewPet = true;
      _flow = _AppFlow.petRegistration;
    });
  }

  void _onDeletePet(int index) {
    if (_pets.length <= 1) return;
    setState(() {
      _pets.removeAt(index);
      if (_activePetIndex >= _pets.length) {
        _activePetIndex = _pets.length - 1;
      }
    });
  }

  void _logout() {
    _repository.clearAll();
    setState(() {
      _selectedIndex = 0;
      _flow = _AppFlow.welcome;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_flow) {
      case _AppFlow.splash:
        body = SplashScreen(onComplete: _openWelcome);
      case _AppFlow.welcome:
        body = WelcomeScreen(
          onLogin: _openLogin,
          onRegister: _openRegister,
        );
      case _AppFlow.login:
        body = LoginScreen(
          onLoginSuccess: _onLoginSuccess,
          onGoToRegister: _openRegister,
          onBack: _openWelcome,
        );
      case _AppFlow.register:
        body = RegisterScreen(
          onRegisterSuccess: _onRegisterSuccess,
          onGoToLogin: _openLogin,
          onBack: _openWelcome,
        );
      case _AppFlow.petRegistration:
        body = PetRegistrationScreen(
          initialPet: _editingExistingPet ? _pet : null,
          onPetSaved: _onPetSaved,
          onBack: () => setState(
            () => _flow = (_editingExistingPet || _addingNewPet)
                ? _AppFlow.dashboard
                : _AppFlow.register,
          ),
        );
      case _AppFlow.dashboard:
        body = _DashboardShell(
          selectedIndex: _selectedIndex,
          onSelectIndex: (index) => setState(() => _selectedIndex = index),
          pet: _pet,
          pets: _pets,
          activePetIndex: _activePetIndex,
          onSelectPet: (i) => setState(() => _activePetIndex = i),
          onAddPet: _openAddPet,
          onDeletePet: _onDeletePet,
          user: _user,
          onEditPet: _openEditPet,
          onSaveProfile: _onUserUpdated,
          themeMode: _themeMode,
          onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
          onSignOut: _logout,
        );
    }

    return MaterialApp(
      title: 'Pet and Animal Care',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: body,
    );
  }
}

class _DashboardShell extends StatelessWidget {
  const _DashboardShell({
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.pet,
    required this.pets,
    required this.activePetIndex,
    required this.onSelectPet,
    required this.onAddPet,
    required this.onDeletePet,
    required this.user,
    required this.onEditPet,
    required this.onSaveProfile,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onSignOut,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final PetProfile pet;
  final List<PetProfile> pets;
  final int activePetIndex;
  final ValueChanged<int> onSelectPet;
  final VoidCallback onAddPet;
  final ValueChanged<int> onDeletePet;
  final UserProfile user;
  final VoidCallback onEditPet;
  final ValueChanged<UserProfile> onSaveProfile;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        onNavigate: onSelectIndex,
        onSearchPets: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PetSearchScreen(
                pets: pets,
                onSelectPet: (selected) {
                  final idx = pets.indexOf(selected);
                  if (idx != -1) onSelectPet(idx);
                },
              ),
            ),
          );
        },
      ),
      CareScreen(pet: pet),
      HealthScreen(pet: pet),
      PetProfileScreen(
        pet: pet,
        pets: pets,
        activePetIndex: activePetIndex,
        onSelectPet: onSelectPet,
        onAddPet: onAddPet,
        onDeletePet: onDeletePet,
        onEditPet: onEditPet,
      ),
      SettingsScreen(
        user: user,
        onSaveProfile: onSaveProfile,
        themeMode: themeMode,
        onThemeModeChanged: onThemeModeChanged,
        onLogout: onSignOut,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelectIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Care',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital_rounded),
            label: 'Health',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded),
            label: 'Pet',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
