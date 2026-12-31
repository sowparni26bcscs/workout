import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/timer_screen.dart';
import 'screens/workouts_screen.dart';
import 'theme/app_theme.dart';

class FitTimeApp extends StatefulWidget {
  const FitTimeApp({super.key});

  @override
  State<FitTimeApp> createState() => _FitTimeAppState();
}

class _FitTimeAppState extends State<FitTimeApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onStart: () => setState(() => _selectedIndex = 1)),
      const TimerScreen(),
      const WorkoutsScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return MaterialApp(
      title: 'Fit time',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.light,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE8EDF5),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer), label: 'Timer'),
            NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center), label: 'Workouts'),
            NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Progress'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
