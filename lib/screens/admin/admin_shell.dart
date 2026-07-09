import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_authors_screen.dart';
import 'admin_quotes_screen.dart';
import 'admin_game_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tabIndex = 0;

  void _goTo(int index) => setState(() => _tabIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      AdminDashboardScreen(onNavigate: _goTo),
      const AdminCategoriesScreen(),
      const AdminAuthorsScreen(),
      const AdminQuotesScreen(),
      const AdminGameScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.mossDark,
        foregroundColor: Colors.white,
        title: const Text('Daily Bloom Admin'),
        elevation: 0,
      ),
      body: SafeArea(child: screens[_tabIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.moss,
        unselectedItemColor: AppColors.inkSoft,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Authors'),
          BottomNavigationBarItem(icon: Icon(Icons.format_quote_outlined), label: 'Quotes'),
          BottomNavigationBarItem(icon: Icon(Icons.videogame_asset_outlined), label: 'Game'),
        ],
      ),
    );
  }
}