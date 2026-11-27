import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../model/jobcard.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onViewAll;

  const HomeScreen({super.key, this.onViewAll});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<JobCard> _parseJobCards(DataSnapshot snapshot) {
    final value = snapshot.value;
    if (value == null || value is! Map) return [];

    final cards = <JobCard>[];
    value.forEach((key, item) {
      if (item is Map) {
        final map = Map<dynamic, dynamic>.from(item);
        map['id'] ??= key.toString();
        cards.add(JobCard.fromMap(map));
      }
    });
    return cards;
  }

  bool _isActiveJob(JobCard card) {
    final s = card.status.toLowerCase();
    return s != 'completed' && s != 'delivered' && s != 'cancelled';
  }

  bool _isReadyJob(JobCard card) {
    final s = card.status.toLowerCase();
    return s == 'completed' || s == 'ready for delivery';
  }

  bool _isToday(DateTime? date, DateTime now) {
    if (date == null) return false;
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  DateTime? _scheduleDateFor(JobCard card) {
    return DateTime.tryParse(card.estimatedDeliveryDate) ??
        DateTime.tryParse(card.docDate);
  }

  String _formatCount(int count) => count.toString().padLeft(2, '0');

  String _formatTime(DateTime date) {
    final local = date.toLocal();
    final hour12 = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final h = hour12.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatPeriod(DateTime date) {
    final local = date.toLocal();
    return local.hour >= 12 ? 'PM' : 'AM';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('jobcards').onValue,
      builder: (context, snapshot) {
        final cards = snapshot.hasData
            ? _parseJobCards(snapshot.data!.snapshot)
            : <JobCard>[];

        final activeCount = cards.where(_isActiveJob).length;
        final readyCount = cards.where(_isReadyJob).length;

        final now = DateTime.now();
        final todaysSchedule =
            cards.where((card) {
              final estimated = DateTime.tryParse(card.estimatedDeliveryDate);
              final created = DateTime.tryParse(card.docDate);
              return _isToday(estimated, now) || _isToday(created, now);
            }).toList()..sort((a, b) {
              final da = _scheduleDateFor(a) ?? now;
              final db = _scheduleDateFor(b) ?? now;
              return da.compareTo(db);
            });

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Cards Row
              Row(
                children: [
                  _buildSummaryCard(
                    title: _formatCount(activeCount),
                    subtitle: 'ACTIVE JOBS',
                    color: const Color(0xFF3B82F6),
                    textColor: Colors.white,
                    icon: Icons.engineering_outlined,
                    isPrimary: true,
                  ),
                  const SizedBox(width: 16),
                  _buildSummaryCard(
                    title: _formatCount(readyCount),
                    subtitle: 'READY',
                    color: const Color(0xFFF1F5F9),
                    textColor: Colors.black87,
                    icon: Icons.check_circle_outline,
                    isPrimary: false,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Low Stock Alert (Dashed)
              DottedBorder(
                color: Colors.grey[300]!,
                strokeWidth: 1.5,
                dashPattern: const [6, 4],
                borderType: BorderType.RRect,
                radius: const Radius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '03 Items',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Low Stock Alerts',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Icon(Icons.chevron_right, color: Colors.grey[300]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Schedule Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's Schedule",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: widget.onViewAll ?? () {},
                    child: const Text(
                      "View All",
                      style: TextStyle(color: Color(0xFF3B82F6)),
                    ),
                  ),
                ],
              ),

              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (todaysSchedule.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'No job cards scheduled for today.',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                )
              else
                ...todaysSchedule.map((card) {
                  final scheduleDate = _scheduleDateFor(card) ?? now;
                  final vehicleName = [
                    card.make,
                    card.model,
                  ].where((s) => s.isNotEmpty).join(' ');
                  final person = card.assignee.isNotEmpty
                      ? card.assignee
                      : card.customerName;
                  final isActive =
                      card.status.toLowerCase() == 'work in progress' ||
                      card.status.toLowerCase() == 'open';

                  return _buildScheduleItem(
                    _formatTime(scheduleDate),
                    _formatPeriod(scheduleDate),
                    vehicleName.isNotEmpty ? vehicleName : card.registrationNo,
                    '${card.jobType} • $person',
                    card.status.toUpperCase(),
                    isActive,
                  );
                }),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScheduleItem(
    String time,
    String period,
    String bike,
    String desc,
    String status,
    bool isActive,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                period,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Container(width: 1, height: 40, color: Colors.grey[100]),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bike,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: isActive ? const Color(0xFF3B82F6) : Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isActive) ...[
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String subtitle,
    required Color color,
    required Color textColor,
    required IconData icon,
    required bool isPrimary,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isPrimary ? Colors.white70 : const Color(0xFF3B82F6),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: isPrimary ? Colors.white70 : Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
