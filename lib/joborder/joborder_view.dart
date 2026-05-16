import 'package:flutter/material.dart';
import 'package:spanner/services/globalvariables.dart';

class JobOrder extends StatefulWidget {
  bool isOrdersSelected = true;

  JobOrder({super.key});

  @override
  State<JobOrder> createState() => _JobOrderState();
}

class _JobOrderState extends State<JobOrder> {
  // AppBarToggle _currentscreen = AppBarToggle.Orders;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          /// 🔴 ORANGE TOP BAR
          SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.all(10),
              color: const Color(0xFFFF5200), // Swiggy orange
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    _tabItem(
                      icon: Icons.receipt_long,
                      text: "ORDERS",
                      isActive: widget.isOrdersSelected,
                    ),
                    _tabItem(
                      icon: Icons.store,
                      text: "BUSINESS",
                      isActive: !widget.isOrdersSelected,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem({
    required IconData icon,
    required String text,
    required bool isActive,
  }) {
    return Expanded(
      child: InkWell(
        onTap: () {
          print('hi');
          setState(() {
            widget.isOrdersSelected = !widget.isOrdersSelected;
          });
        },
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isActive ? Colors.black : Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.black : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
