import 'package:flutter/material.dart';
import 'package:spanner/home/home.dart';
import 'package:spanner/joborder/joborder_original_view.dart';
import 'package:spanner/joborderlistview/joborderlist_view.dart';
import 'package:spanner/settings/settings.dart';
import 'package:spanner/splash/splash.dart';

class WorkshopDashboard extends StatefulWidget {
  const WorkshopDashboard({super.key});

  @override
  State<WorkshopDashboard> createState() => _WorkshopDashboardState();
}

class _WorkshopDashboardState extends State<WorkshopDashboard> {
  int _currentindex = 0;
  final Screen = [HomeScreen(), JobOrderList(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SPANNER',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
                letterSpacing: 1.2,
              ),
            ),
            const Text(
              'Workshop',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.notifications_none, color: Colors.grey[400]),
        //     onPressed: () {},
        //   ),
        //   const Padding(
        //     padding: EdgeInsets.only(right: 16.0),
        //     child: CircleAvatar(backgroundColor: Color(0xFFEEDCC6), radius: 18),
        //   ),
        // ],
      ),
      body: Screen[_currentindex],
      bottomNavigationBar: BottomNavigationBar(
        onTap: (value) {
          setState(() {
            _currentindex = value;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3B82F6),
        unselectedItemColor: Colors.grey,
        currentIndex: _currentindex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'HOME',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            label: 'JOBS',
          ),
          // BottomNavigationBarItem(
          //   icon: Icon(Icons.shopping_bag_outlined),
          //   label: 'STOCK',
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'SETTINGS',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => NewJobCardScreen()));
        },
        backgroundColor: const Color(0xFF3B82F6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
