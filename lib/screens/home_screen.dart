import 'package:flutter/material.dart';
import 'my_apps_screen.dart';
import 'google_groups_screen.dart';
import 'developers_screen.dart';
import 'today_screenshots_screen.dart';
import 'mutual_testing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const TodayScreenshotsScreen(),
    const MyAppsScreen(),
    const MutualTestingScreen(),
    const DevelopersScreen(),
    const GoogleGroupsScreen(),
  ];

  final List<String> _titles = [
    'Today\'s Screenshots',
    'My Apps',
    'Mutual Testing',
    'Developers',
    'Google Groups',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.apps),
            label: 'My Apps',
          ),
          NavigationDestination(
            icon: Icon(Icons.sync),
            label: 'Testing',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Devs',
          ),
          NavigationDestination(
            icon: Icon(Icons.group_work),
            label: 'Groups',
          ),
        ],
      ),
    );
  }
}
