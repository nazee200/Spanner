import 'package:flutter/material.dart';
import 'package:spanner/billing/billing_view.dart';
import '../configure/confgure.dart';
import '../home/home.dart';
import '../joborderlistview/joborderlist_view.dart';
import '../settings/settings.dart';

class WorkshopDashboard extends StatefulWidget {
  const WorkshopDashboard({super.key});

  @override
  State<WorkshopDashboard> createState() => _WorkshopDashboardState();
}

class _WorkshopDashboardState extends State<WorkshopDashboard> {
  static const Color _navy = Color(0xFF0A2458);

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(onViewAll: () => setState(() => _currentIndex = 1)),
      const JobOrderList(),
      //const ConfigureScreen(),
      BillingScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _navy,
        unselectedItemColor: const Color(0xFF94A3B8),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: 'Jobs',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.tune_outlined),
          //   activeIcon: Icon(Icons.tune),
          //   label: 'Configure',
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.currency_rupee_outlined),
            activeIcon: Icon(Icons.currency_rupee_outlined),
            label: 'Bill',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
