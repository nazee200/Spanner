import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class JobOrderList extends StatelessWidget {
  JobOrderList({super.key});
  List<Map<dynamic, dynamic>> jobcard = [];

  final Color primaryBlue = const Color(0xFF2840A9);
  final Color textGrey = const Color(0xFF8895A7);

  @override
  Widget build(BuildContext context) {
    jobcard = [];
    return FutureBuilder(
      future: getJobCards(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        print(jobcard);
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                // _buildHeader(),
                // const SizedBox(height: 16),
                _buildTabs(),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemBuilder: (context, index) {
                      return _buildJobCard(
                        jobId: jobcard[index]['DocNo'],
                        bikeName: jobcard[index]['vehicleno'],
                        customerName: jobcard[index]['customername'],
                        stageText: 'In Repair',
                        stageColor: const Color(0xFFE76523),
                        stageBgColor: const Color(0xFFFEF5ED),
                        stageIndex: 1, // 0-based index for the 4 segments
                        footerLeftIcon: Icons.access_time_filled,
                        footerLeftText: 'Started 2h ago',
                        footerRightText: 'Next: Quality Check',
                      );
                    },
                    itemCount: jobcard.length,
                  ),

                  // (
                  //   padding: const EdgeInsets.symmetric(horizontal: 20),
                  //   children:
                  //   _buildJobCard(
                  //     jobId: '#SPN-398',
                  //     bikeName: 'Ducati Panigale V4',
                  //     customerName: 'Sarah Jenkins',
                  //     stageText: 'Quality Check',
                  //     stageColor: const Color(0xFF2C64E3),
                  //     stageBgColor: const Color(0xFFEEF3FD),
                  //     stageIndex: 2,
                  //     footerLeftIcon: Icons.fact_check,
                  //     footerLeftText: 'Ready for testing',
                  //     footerRightText: 'Next: Ready',
                  //   ),
                  //   },
                  //   _buildJobCard(
                  //     jobId: '#SPN-385',
                  //     bikeName: 'Honda CB500X',
                  //     customerName: 'Leo G.',
                  //     stageText: 'READY FOR PICKUP',
                  //     stageColor: const Color(0xFF14A346),
                  //     stageBgColor: const Color(0xFFEAF8ED),
                  //     stageIndex: 3,
                  //     footerLeftIcon: Icons.check_circle,
                  //     footerLeftText: 'Invoice Ready',
                  //     footerRightText: 'Archive',
                  //     footerRightIcon: Icons.archive,
                  //     isCompleted: true,
                  //   ),
                  //   const SizedBox(height: 20),
                  // ],
                ),
              ],
            ),
          ),
          // bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  // --- Header Section ---
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WORKSHOP MANAGER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: primaryBlue.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Spanner',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: primaryBlue,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.search, color: Colors.grey, size: 24),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: primaryBlue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primaryBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: const Icon(Icons.add, color: Colors.white, size: 24),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Tabs Section ---
  Widget _buildTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildTabChip('Active Jobs (12)', true),
          const SizedBox(width: 10),
          _buildTabChip('Completed', false),
          const SizedBox(width: 10),
          _buildTabChip('Inventory', false),
        ],
      ),
    );
  }

  Widget _buildTabChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? primaryBlue : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? null : Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : textGrey,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  // --- Job Card Widget ---
  Widget _buildJobCard({
    required String jobId,
    required String bikeName,
    required String customerName,
    required String stageText,
    required Color stageColor,
    required Color stageBgColor,
    required int stageIndex,
    required IconData footerLeftIcon,
    required String footerLeftText,
    required String footerRightText,
    IconData? footerRightIcon,
    bool isCompleted = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Top (Info + Image)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    jobId,
                    style: TextStyle(
                      color: primaryBlue.withOpacity(0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bikeName,
                    style: const TextStyle(
                      color: Color(0xFF1E2432),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.person, size: 14, color: textGrey),
                      const SizedBox(width: 4),
                      Text(
                        customerName,
                        style: TextStyle(color: textGrey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              // Placeholder for Bike Image
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF262626),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.motorcycle,
                  color: Colors.white54,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Status Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: stageBgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  'WORKSHOP STAGE',
                  style: TextStyle(
                    color: stageColor.withOpacity(0.6),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stageText,
                  style: TextStyle(
                    color: stageColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                // Progress Dashes
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      width: 30,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == stageIndex
                            ? stageColor
                            : stageColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    footerLeftIcon,
                    size: 16,
                    color: isCompleted ? stageColor : textGrey,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    footerLeftText,
                    style: TextStyle(
                      color: isCompleted ? stageColor : textGrey,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    footerRightText,
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (footerRightIcon != null) ...[
                    const SizedBox(width: 4),
                    Icon(footerRightIcon, size: 16, color: primaryBlue),
                  ] else ...[
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 10, color: primaryBlue),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Bottom Navigation ---
  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E9F2), width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(Icons.build, 'JOBS', true),
            _buildNavItem(Icons.inventory_2_outlined, 'PARTS', false),
            _buildNavItem(Icons.people_outline, 'CLIENTS', false),
            _buildNavItem(Icons.bar_chart, 'STATS', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isSelected ? primaryBlue : const Color(0xFF9EA6C1),
          size: 26,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isSelected ? primaryBlue : const Color(0xFF9EA6C1),
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Future<void> getJobCards() async {
    DatabaseReference ref = FirebaseDatabase.instance.ref();
    final snapshot = await ref.child('job card').get();

    if (snapshot.exists) {
      final data = snapshot.value as Map;
      print('from job $data');
      data.forEach((key, value) {
        final data = value as Map;
        print(data);
        jobcard.add(value);
        print(jobcard);
      });
      print(jobcard);
    }
  }
}
