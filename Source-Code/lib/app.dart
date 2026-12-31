import 'package:material_ui/material_ui.dart';

import 'models/pet_models.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/pet_profile_screen.dart';
import 'screens/pet_registration_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AppFlow { splash, welcome, login, register, petRegistration, dashboard }

class PetCareApp extends StatefulWidget {
  const PetCareApp({super.key});

  @override
  State<PetCareApp> createState() => _PetCareAppState();
}

class _PetCareAppState extends State<PetCareApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  _AppFlow _flow = _AppFlow.splash;
  int _selectedIndex = 0;

  UserProfile? _user;
  PetProfile _pet = const PetProfile(
    type: PetType.dog,
    name: 'Buddy',
    age: '2 years',
    breed: 'Golden Retriever',
    gender: 'Male',
    weightKg: 24.5,
  );
  bool _editingExistingPet = false;

  void _openWelcome() => setState(() => _flow = _AppFlow.welcome);
  void _openLogin() => setState(() => _flow = _AppFlow.login);
  void _openRegister() => setState(() => _flow = _AppFlow.register);

  void _onLoginSuccess(UserProfile user) {
    setState(() {
      _user = user;
      _flow = _AppFlow.dashboard;
      _selectedIndex = 0;
    });
  }

  void _onRegisterSuccess(UserProfile user) {
    setState(() {
      _user = user;
      _editingExistingPet = false;
      _flow = _AppFlow.petRegistration;
    });
  }

  void _onPetSaved(PetProfile pet) {
    setState(() {
      _pet = pet;
      _flow = _AppFlow.dashboard;
      _selectedIndex = _editingExistingPet ? 3 : 0;
      _editingExistingPet = false;
    });
  }

  void _openEditPet() {
    setState(() {
      _editingExistingPet = true;
      _flow = _AppFlow.petRegistration;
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
            () => _flow =
                _editingExistingPet ? _AppFlow.dashboard : _AppFlow.register,
          ),
        );
      case _AppFlow.dashboard:
        body = _DashboardShell(
          selectedIndex: _selectedIndex,
          onSelectIndex: (index) => setState(() => _selectedIndex = index),
          pet: _pet,
          user: _user,
          onEditPet: _openEditPet,
          onSignOut: _openWelcome,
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
    required this.user,
    required this.onEditPet,
    required this.onSignOut,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final PetProfile pet;
  final UserProfile? user;
  final VoidCallback onEditPet;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(onNavigate: onSelectIndex),
      const _PlaceholderTab(
        icon: Icons.menu_book_rounded,
        title: 'Care Guide',
        description:
            'Daily feeding schedules, grooming checklists, and seasonal tips for dogs and cats.',
      ),
      const _PlaceholderTab(
        icon: Icons.local_hospital_rounded,
        title: 'Vet & Vaccines',
        description:
            'Keep clinic appointments, vaccination records, and health notes organized.',
      ),
      PetProfileScreen(
        pet: pet,
        onEditPet: onEditPet,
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
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 42, color: scheme.primary),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
