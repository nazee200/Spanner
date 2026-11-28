import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../model/jobcard.dart';
import '../joborder/joborder_original_view.dart';
import '../editjobcard/editjobcard_view.dart';

class JobOrderList extends StatefulWidget {
  final void Function(JobCard jobCard)? onTapJobCard;

  const JobOrderList({super.key, this.onTapJobCard});

  @override
  State<JobOrderList> createState() => _JobOrderListState();
}

class _JobOrderListState extends State<JobOrderList> {
  static const Color _navy = Color(0xFF0A2458);
  static const Color _bgColor = Color(0xFFF8FAFC);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = 'All';

  static const List<String> _statusFilters = [
    'All',
    'Open',
    'Work In Progress',
    'Completed',
    'Delivered',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

    cards.sort((a, b) => b.docDate.compareTo(a.docDate));
    return cards;
  }

  List<JobCard> _applyFilters(List<JobCard> cards) {
    return cards.where((card) {
      final matchesStatus =
          _selectedStatus == 'All' ||
          card.status.toLowerCase() == _selectedStatus.toLowerCase();

      if (!matchesStatus) return false;
      if (_searchQuery.isEmpty) return true;

      final q = _searchQuery.toLowerCase();
      return card.docNo.toLowerCase().contains(q) ||
          card.customerName.toLowerCase().contains(q) ||
          card.mobileNo.toLowerCase().contains(q) ||
          card.registrationNo.toLowerCase().contains(q) ||
          card.make.toLowerCase().contains(q) ||
          card.model.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      // appBar: AppBar(
      //   backgroundColor: _bgColor,
      //   elevation: 0,
      //   centerTitle: true,
      //   title: const Text(
      //     'JOB CARDS',
      //     style: TextStyle(
      //       color: _navy,
      //       fontSize: 16,
      //       fontWeight: FontWeight.w800,
      //       letterSpacing: 1.0,
      //     ),
      //   ),
      // ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const NewJobCardScreen()));
        },
        icon: const Icon(Icons.add),
        label: const Text(
          'NEW JOB',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.6),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search by job no, customer, phone, or reg no...',
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search, color: _labelColor),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: _labelColor),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _navy, width: 1.5),
                ),
              ),
            ),
          ),

          // Status Filter Chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _statusFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = _statusFilters[index];
                final selected = _selectedStatus == status;
                return ChoiceChip(
                  label: Text(status),
                  selected: selected,
                  selectedColor: _navy,
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(color: selected ? _navy : _borderColor),
                  onSelected: (_) => setState(() => _selectedStatus = status),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Live Job Cards List
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: FirebaseDatabase.instance.ref('jobcards').onValue,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: _navy),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load job cards: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _labelColor),
                      ),
                    ),
                  );
                }

                final allCards = snapshot.hasData
                    ? _parseJobCards(snapshot.data!.snapshot)
                    : <JobCard>[];
                final filteredCards = _applyFilters(allCards);

                if (filteredCards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 52,
                          color: _labelColor.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          allCards.isEmpty
                              ? 'No job cards yet'
                              : 'No matching job cards',
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          allCards.isEmpty
                              ? 'Tap NEW JOB to create your first job card.'
                              : 'Try clearing your search or status filter.',
                          style: const TextStyle(
                            color: _labelColor,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: filteredCards.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final card = filteredCards[index];
                    return _JobCardTile(
                      jobCard: card,
                      onTap: () {
                        if (card.isCompleted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Job Card ${card.docNo} is Completed and locked.',
                              ),
                            ),
                          );
                          return;
                        }
                        if (widget.onTapJobCard != null) {
                          widget.onTapJobCard!(card);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EditJobCardScreen(jobCard: card),
                            ),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCardTile extends StatelessWidget {
  final JobCard jobCard;
  final VoidCallback? onTap;

  const _JobCardTile({required this.jobCard, this.onTap});

  static const Color _navy = Color(0xFF0A2458);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  String _monthgetter(int n) {
    switch (n) {
      case 1:
        return 'Jan';
      case 2:
        return 'Feb';
      case 3:
        return 'Mar';
      case 4:
        return 'Apr';
      case 5:
        return 'May';
      case 6:
        return 'Jun';
      case 7:
        return 'Jul';
      case 8:
        return 'Aug';
      case 9:
        return 'Sep';
      case 10:
        return 'Oct';
      case 11:
        return 'Nov';
      default:
        return 'Dec';
    }
  }

  String _formatIsoDate(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    return '$d $_monthgetter(m) ${parsed.year}';
  }

  Color _statusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'ready for delivery':
        return const Color(0xFFDCFCE7);
      case 'delivered':
        return const Color(0xFFE0E7FF);
      case 'work in progress':
      case 'parts pending':
        return const Color(0xFFFEF3C7);
      case 'cancelled':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFFE0F2FE);
    }
  }

  Color _statusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'ready for delivery':
        return const Color(0xFF166534);
      case 'delivered':
        return const Color(0xFF3730A3);
      case 'work in progress':
      case 'parts pending':
        return const Color(0xFF92400E);
      case 'cancelled':
        return const Color(0xFF991B1B);
      default:
        return const Color(0xFF075985);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleTitle = [
      jobCard.make,
      jobCard.model,
      if (jobCard.year.isNotEmpty) '(${jobCard.year})',
    ].where((s) => s.isNotEmpty).join(' ');

    final firstComplaint = jobCard.complaints.isNotEmpty
        ? jobCard.complaints.first
        : null;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: _borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Job Card No, Job Type, Status Badge
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          jobCard.docNo,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            jobCard.jobType,
                            style: const TextStyle(
                              color: _labelColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusBgColor(jobCard.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      jobCard.status.toUpperCase(),
                      style: TextStyle(
                        color: _statusTextColor(jobCard.status),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Vehicle Headline & Registration Plate
              Row(
                children: [
                  const Icon(Icons.two_wheeler, color: _navy, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vehicleTitle.isEmpty ? 'Vehicle' : vehicleTitle,
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (jobCard.registrationNo.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _navy.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _navy.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        jobCard.registrationNo,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Customer Name & Phone
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    color: _labelColor,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${jobCard.customerName}  •  ${jobCard.mobileNo}',
                      style: const TextStyle(
                        color: _labelColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Quick Specs Row (Odometer + Fuel Level + Delivery Date)
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  if (jobCard.odometerReading.isNotEmpty)
                    _MiniSpec(
                      icon: Icons.speed,
                      text: '${jobCard.odometerReading} km',
                    ),
                  if (jobCard.fuelLevel.isNotEmpty)
                    _MiniSpec(
                      icon: Icons.local_gas_station_outlined,
                      text: 'Fuel ${jobCard.fuelLevel}',
                    ),
                  if (jobCard.estimatedDeliveryDate.isNotEmpty)
                    _MiniSpec(
                      icon: Icons.event_outlined,
                      text:
                          'Due ${_formatIsoDate(jobCard.estimatedDeliveryDate)}',
                    ),
                ],
              ),

              // Complaints Summary Box
              if (jobCard.complaints.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.build_outlined,
                            size: 14,
                            color: _navy,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${jobCard.complaints.length} '
                            '${jobCard.complaints.length == 1 ? 'Complaint' : 'Complaints'}',
                            style: const TextStyle(
                              color: _navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              jobCard.complaints
                                  .map((c) => c.category)
                                  .toSet()
                                  .join(', '),
                              style: const TextStyle(
                                color: _labelColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (firstComplaint != null &&
                          firstComplaint.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          firstComplaint.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _labelColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // Footer: Created Date & Assignee
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Created ${_formatIsoDate(jobCard.docDate)}',
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (jobCard.assignee.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.engineering_outlined,
                          size: 14,
                          color: _labelColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          jobCard.assignee,
                          style: const TextStyle(
                            color: _labelColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSpec extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniSpec({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color.fromARGB(255, 254, 254, 255)),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: Color.fromARGB(255, 253, 253, 254),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
