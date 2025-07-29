import 'package:flutter/material.dart';
import 'package:wavy/features/feed/feed_screen.dart';
import 'package:wavy/features/home/home_screen.dart';
import 'package:wavy/theme/app_theme.dart';
import 'package:wavy/theme/colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wavy',
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    FeedScreen(),
    const HomeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.primary.withAlpha(20),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: AppColors.surface,
          elevation: 0,
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          destinations: [
            NavigationDestination(
              icon: Icon(
                Icons.music_note_outlined,
                color: AppColors.textLight,
              ),
              selectedIcon: Icon(
                Icons.music_note,
                color: AppColors.primary,
              ),
              label: 'Feed',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.map_outlined,
                color: AppColors.textLight,
              ),
              selectedIcon: Icon(
                Icons.map,
                color: AppColors.primary,
              ),
              label: 'Mapa',
            ),
          ],
        ),
      ),
    );
  }
}
