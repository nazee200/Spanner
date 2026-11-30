import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../model/jobcard.dart';
import '../services/commonfunction.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  static const Color _navy = Color(0xFF0A2458);
  static const Color _bgColor = Color(0xFFF8FAFC);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  int _selectedTab = 0; // 0 = Ready to Bill, 1 = Bills History

  List<JobCard> _parseReadyJobCards(DataSnapshot snapshot) {
    final value = snapshot.value;
    if (value == null || value is! Map) return [];
    final cards = <JobCard>[];
    value.forEach((key, item) {
      if (item is Map) {
        final map = Map<dynamic, dynamic>.from(item);
        map['id'] ??= key.toString();
        final card = JobCard.fromMap(map);
        final status = card.status.toLowerCase();
        if (status == 'completed' || status == 'ready for delivery') {
          cards.add(card);
        }
      }
    });
    cards.sort((a, b) => b.docDate.compareTo(a.docDate));
    return cards;
  }

  List<Bill> _parseBills(DataSnapshot snapshot) {
    final value = snapshot.value;
    if (value == null || value is! Map) return [];
    final bills = <Bill>[];
    value.forEach((key, item) {
      if (item is Map) {
        final map = Map<dynamic, dynamic>.from(item);
        map['id'] ??= key.toString();
        bills.add(Bill.fromMap(map));
      }
    });
    bills.sort((a, b) => b.billDate.compareTo(a.billDate));
    return bills;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'BILLING',
          style: TextStyle(
            color: _navy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  _buildSegmentButton(
                    0,
                    Icons.receipt_long_outlined,
                    'Ready to Bill',
                  ),
                  _buildSegmentButton(1, Icons.payments_outlined, 'Bills'),
                ],
              ),
            ),
          ),
          Expanded(
            child: _selectedTab == 0
                ? _buildReadyToBillList()
                : _buildBillsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(int index, IconData icon, String label) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? _navy : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : _navy),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : _navy,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadyToBillList() {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('jobcards').onValue,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _navy));
        }

        final readyCards = snapshot.hasData
            ? _parseReadyJobCards(snapshot.data!.snapshot)
            : <JobCard>[];

        if (readyCards.isEmpty) {
          return const Center(
            child: Text(
              'No completed job cards ready for billing.',
              style: TextStyle(color: _labelColor),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: readyCards.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final card = readyCards[index];
            final vehicle = [
              card.make,
              card.model,
            ].where((s) => s.isNotEmpty).join(' ');
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.docNo,
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${vehicle.isEmpty ? 'Vehicle' : vehicle} • ${card.registrationNo}',
                          style: const TextStyle(
                            color: _navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${card.customerName} • ${card.mobileNo}',
                          style: const TextStyle(
                            color: _labelColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CreateBillScreen(jobCard: card),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'BILL NOW',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBillsList() {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('bills').onValue,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _navy));
        }

        final bills = snapshot.hasData
            ? _parseBills(snapshot.data!.snapshot)
            : <Bill>[];

        if (bills.isEmpty) {
          return const Center(
            child: Text(
              'No bills generated yet.',
              style: TextStyle(color: _labelColor),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: bills.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final bill = bills[index];
            final isPaid = bill.paymentStatus.toLowerCase() == 'paid';
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        bill.billNo,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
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
                              bill.paymentMode.toUpperCase(),
                              style: const TextStyle(
                                color: _navy,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isPaid
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              bill.paymentStatus.toUpperCase(),
                              style: TextStyle(
                                color: isPaid
                                    ? const Color(0xFF166534)
                                    : const Color(0xFF92400E),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${bill.customerName} • ${bill.registrationNo}',
                              style: const TextStyle(
                                color: _navy,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${bill.jobCardDocNo} • ${formatIsoDate(bill.billDate)}',
                              style: const TextStyle(
                                color: _labelColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${bill.grandTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _LaborDraft {
  final TextEditingController nameController;
  final TextEditingController priceController;

  _LaborDraft({String name = '', String price = ''})
    : nameController = TextEditingController(text: name),
      priceController = TextEditingController(text: price);

  void dispose() {
    nameController.dispose();
    priceController.dispose();
  }
}

class _SpareDraft {
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController rateController;

  _SpareDraft({String name = '', String qty = '1', String rate = ''})
    : nameController = TextEditingController(text: name),
      qtyController = TextEditingController(text: qty),
      rateController = TextEditingController(text: rate);

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    rateController.dispose();
  }
}

class CreateBillScreen extends StatefulWidget {
  final JobCard jobCard;

  const CreateBillScreen({super.key, required this.jobCard});

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  static const Color _navy = Color(0xFF0A2458);
  static const Color _bgColor = Color(0xFFF8FAFC);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late final String _billNo;
  late final DateTime _billDate;

  late List<_LaborDraft> _laborItems;
  late List<_SpareDraft> _spareItems;

  final _discountController = TextEditingController(text: '0');
  final _taxController = TextEditingController(text: '0');
  final _paidAmountController = TextEditingController();
  final _paymentRefController = TextEditingController();
  final _remarksController = TextEditingController();

  String _paymentMode = 'Cash';
  bool _isSaving = false;

  static const List<String> _paymentModes = ['Cash', 'Card', 'UPI'];

  @override
  void initState() {
    super.initState();
    _billDate = DateTime.now();
    final shortCode = _uuid.v4().substring(0, 6).toUpperCase();
    _billNo =
        'INV-${_billDate.year}${_billDate.month.toString().padLeft(2, '0')}${_billDate.day.toString().padLeft(2, '0')}-$shortCode';

    _laborItems = widget.jobCard.jobs.isNotEmpty
        ? widget.jobCard.jobs
              .map(
                (j) => _LaborDraft(
                  name: j.name,
                  price: j.price > 0 ? j.price.toStringAsFixed(2) : '',
                ),
              )
              .toList()
        : [_LaborDraft()];

    _spareItems = widget.jobCard.spares
        .map(
          (s) => _SpareDraft(
            name: s.name,
            qty: s.quantity.toString(),
            rate: s.rate > 0 ? s.rate.toStringAsFixed(2) : '',
          ),
        )
        .toList();

    _syncPaidAmountToTotal();
  }

  @override
  void dispose() {
    for (final l in _laborItems) {
      l.dispose();
    }
    for (final s in _spareItems) {
      s.dispose();
    }
    _discountController.dispose();
    _taxController.dispose();
    _paidAmountController.dispose();
    _paymentRefController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  double get _laborTotal => _laborItems.fold(
    0.0,
    (sum, item) => sum + (double.tryParse(item.priceController.text) ?? 0.0),
  );

  double get _sparesTotal => _spareItems.fold(0.0, (sum, item) {
    final qty = int.tryParse(item.qtyController.text) ?? 0;
    final rate = double.tryParse(item.rateController.text) ?? 0.0;
    return sum + (qty * rate);
  });

  double get _discount => double.tryParse(_discountController.text) ?? 0.0;
  double get _taxAmount => double.tryParse(_taxController.text) ?? 0.0;

  double get _grandTotal {
    final total = (_laborTotal + _sparesTotal) - _discount + _taxAmount;
    return total < 0 ? 0.0 : total;
  }

  void _syncPaidAmountToTotal() {
    _paidAmountController.text = _grandTotal.toStringAsFixed(2);
  }

  Future<void> _saveBill() async {
    if (!_formKey.currentState!.validate()) return;

    final jobs = _laborItems
        .where((l) => l.nameController.text.trim().isNotEmpty)
        .map(
          (l) => Job(
            name: l.nameController.text.trim(),
            price: double.tryParse(l.priceController.text) ?? 0.0,
          ),
        )
        .toList();

    final spares = _spareItems
        .where((s) => s.nameController.text.trim().isNotEmpty)
        .map(
          (s) => Spare(
            name: s.nameController.text.trim(),
            quantity: int.tryParse(s.qtyController.text) ?? 1,
            rate: double.tryParse(s.rateController.text) ?? 0.0,
          ),
        )
        .toList();

    final grandTotal = _grandTotal;
    final paidAmount =
        double.tryParse(_paidAmountController.text) ?? grandTotal;
    final balanceDue = (grandTotal - paidAmount) > 0
        ? (grandTotal - paidAmount)
        : 0.0;
    final paymentStatus = paidAmount <= 0
        ? 'Unpaid'
        : (balanceDue > 0.01 ? 'Partial' : 'Paid');

    setState(() => _isSaving = true);

    try {
      final billId = _uuid.v4();
      final jc = widget.jobCard;
      final vehicleSummary = [
        jc.make,
        jc.model,
        jc.year,
      ].where((s) => s.isNotEmpty).join(' ');

      final bill = Bill(
        id: billId,
        billNo: _billNo,
        billDate: _billDate.toIso8601String(),
        jobCardId: jc.id,
        jobCardDocNo: jc.docNo,
        customerName: jc.customerName,
        mobileNo: jc.mobileNo,
        registrationNo: jc.registrationNo,
        vehicleSummary: vehicleSummary,
        jobs: jobs,
        spares: spares,
        laborTotal: _laborTotal,
        sparesTotal: _sparesTotal,
        discount: _discount,
        taxAmount: _taxAmount,
        grandTotal: grandTotal,
        paymentMode: _paymentMode,
        paymentRef: _paymentRefController.text.trim().isEmpty
            ? null
            : _paymentRefController.text.trim(),
        paidAmount: paidAmount,
        balanceDue: balanceDue,
        paymentStatus: paymentStatus,
        remarks: _remarksController.text.trim().isEmpty
            ? null
            : _remarksController.text.trim(),
      );

      // 1. Save bill in Firebase
      await FirebaseDatabase.instance
          .ref('bills')
          .child(billId)
          .set(bill.toMap());

      // 2. Mark job card as Delivered & attach jobs/spares/statusHistory
      final updatedHistory = List<StatusLog>.from(jc.statusHistory)
        ..add(
          StatusLog(
            status: 'Delivered',
            remarks: 'Billed $_billNo • $_paymentMode ($paymentStatus)',
            updatedAt: _billDate.toIso8601String(),
          ),
        );

      await FirebaseDatabase.instance.ref('jobcards').child(jc.id).update({
        'status': 'Delivered',
        'deliveredDate': _billDate.toIso8601String(),
        'jobs': jobs.map((j) => j.toMap()).toList(),
        'spares': spares.map((s) => s.toMap()).toList(),
        'statusHistory': updatedHistory.map((s) => s.toMap()).toList(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Bill $_billNo saved ($_paymentMode - $paymentStatus)'),
        ),
      );
      Navigator.of(context).pop(bill);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save bill: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jc = widget.jobCard;
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: _navy, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'GENERATE BILL',
          style: TextStyle(
            color: _navy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Invoice & Job Card Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _billNo,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        jc.docNo,
                        style: const TextStyle(
                          color: _labelColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${jc.customerName} • ${jc.mobileNo}',
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${jc.make} ${jc.model} (${jc.registrationNo})',
                    style: const TextStyle(color: _labelColor, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Labor Items
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle('LABOR CHARGES'),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _laborItems.add(_LaborDraft())),
                  icon: const Icon(Icons.add_circle_outline, color: _navy),
                  label: const Text(
                    'Add Labor',
                    style: TextStyle(color: _navy, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            ...List.generate(_laborItems.length, (index) {
              final item = _laborItems[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: item.nameController,
                        decoration: _inputDecoration('Service / labor name'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: item.priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration('₹ Price'),
                        onChanged: (_) => setState(_syncPaidAmountToTotal),
                      ),
                    ),
                    if (_laborItems.length > 1)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          setState(() {
                            _laborItems.removeAt(index).dispose();
                            _syncPaidAmountToTotal();
                          });
                        },
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Spare Parts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle('SPARE PARTS'),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _spareItems.add(_SpareDraft())),
                  icon: const Icon(Icons.add_circle_outline, color: _navy),
                  label: const Text(
                    'Add Spare',
                    style: TextStyle(color: _navy, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            ...List.generate(_spareItems.length, (index) {
              final item = _spareItems[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: item.nameController,
                        decoration: _inputDecoration('Spare part name'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 56,
                      child: TextFormField(
                        controller: item.qtyController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Qty'),
                        onChanged: (_) => setState(_syncPaidAmountToTotal),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextFormField(
                        controller: item.rateController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration('₹ Rate'),
                        onChanged: (_) => setState(_syncPaidAmountToTotal),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () {
                        setState(() {
                          _spareItems.removeAt(index).dispose();
                          _syncPaidAmountToTotal();
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Discount & Tax
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('DISCOUNT (₹)'),
                      TextFormField(
                        controller: _discountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration('0'),
                        onChanged: (_) => setState(_syncPaidAmountToTotal),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('TAX / GST (₹)'),
                      TextFormField(
                        controller: _taxController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: _inputDecoration('0'),
                        onChanged: (_) => setState(_syncPaidAmountToTotal),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Totals Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Column(
                children: [
                  _totalRow('Labor Total', _laborTotal),
                  _totalRow('Spares Total', _sparesTotal),
                  if (_discount > 0) _totalRow('Discount', -_discount),
                  if (_taxAmount > 0) _totalRow('Tax / GST', _taxAmount),
                  const Divider(height: 18),
                  _totalRow('Grand Total', _grandTotal, isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Payment Collection
            _sectionTitle('PAYMENT COLLECTION'),
            const SizedBox(height: 10),
            _fieldLabel('MODE OF PAYMENT *'),
            Wrap(
              spacing: 10,
              children: _paymentModes.map((mode) {
                final selected = _paymentMode == mode;
                return ChoiceChip(
                  label: Text(mode),
                  selected: selected,
                  selectedColor: _navy,
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _navy,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(color: selected ? _navy : _borderColor),
                  onSelected: (_) => setState(() => _paymentMode = mode),
                );
              }).toList(),
            ),
            if (_paymentMode != 'Cash') ...[
              const SizedBox(height: 14),
              _fieldLabel('$_paymentMode REFERENCE / LAST 4 DIGITS'),
              TextFormField(
                controller: _paymentRefController,
                decoration: _inputDecoration('Optional transaction reference'),
              ),
            ],
            const SizedBox(height: 14),
            _fieldLabel('AMOUNT COLLECTED (₹) *'),
            TextFormField(
              controller: _paidAmountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _inputDecoration('Enter amount collected'),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val < 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 14),
            _fieldLabel('BILLING REMARKS'),
            TextFormField(
              controller: _remarksController,
              decoration: _inputDecoration('Optional note for receipt'),
            ),
            const SizedBox(height: 22),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveBill,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'COLLECT ₹${_grandTotal.toStringAsFixed(2)} & SAVE BILL',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isBold ? _navy : _labelColor,
              fontSize: isBold ? 15 : 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: isBold ? _navy : _labelColor,
              fontSize: isBold ? 16 : 13,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _navy,
        fontSize: 14,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: _labelColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _navy, width: 1.5),
      ),
    );
  }
}
