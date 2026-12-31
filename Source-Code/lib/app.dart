import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

enum _AppFlow { splash, welcome, dashboard }

class PetCareApp extends StatefulWidget {
  const PetCareApp({super.key});

  @override
  State<PetCareApp> createState() => _PetCareAppState();
}

class _PetCareAppState extends State<PetCareApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  _AppFlow _flow = _AppFlow.splash;
  int _selectedIndex = 0;

  void _openDashboard() {
    setState(() {
      _flow = _AppFlow.dashboard;
      _selectedIndex = 0;
    });
  }

  void _returnToWelcome() {
    setState(() {
      _flow = _AppFlow.welcome;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_flow) {
      case _AppFlow.splash:
        body = SplashScreen(onComplete: _returnToWelcome);
      case _AppFlow.welcome:
        body = WelcomeScreen(
          onLogin: _openDashboard,
          onRegister: _openDashboard,
        );
      case _AppFlow.dashboard:
        body = _DashboardShell(
          selectedIndex: _selectedIndex,
          onSelectIndex: (index) => setState(() => _selectedIndex = index),
          onSignOut: _returnToWelcome,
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
    required this.onSignOut,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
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
      _ProfileTab(onSignOut: onSignOut),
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
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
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

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      Icons.pets_rounded,
                      size: 30,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pet Parent',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pet and Animal Care Member',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Back to Welcome'),
          ),
        ],
      ),
    );
  }
}
