import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../model/jobcard.dart';

class _ComplaintDraft {
  String category;
  final TextEditingController descriptionController;

  _ComplaintDraft({this.category = 'General', String initialDescription = ''})
    : descriptionController = TextEditingController(text: initialDescription);

  void dispose() => descriptionController.dispose();
}

class NewJobCardScreen extends StatefulWidget {
  const NewJobCardScreen({super.key});

  @override
  State<NewJobCardScreen> createState() => _NewJobCardScreenState();
}

class _NewJobCardScreenState extends State<NewJobCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  // Colors matching Spanner UI
  static const Color _navy = Color(0xFF0A2458);
  static const Color _bgColor = Color(0xFFF8FAFC);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  // Job Card & Assignment
  late final String _docNo;
  late final DateTime _docDate;
  String _jobType = 'General Service';
  DateTime _estimatedDeliveryDate = DateTime.now().add(const Duration(days: 1));
  final _assigneeController = TextEditingController();

  // Customer Details
  final _customerNameController = TextEditingController();
  final _mobileNoController = TextEditingController();

  // Vehicle Details
  final _regNoController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _odometerController = TextEditingController();
  String _fuelLevel = '1/2';
  final _variantController = TextEditingController();
  String? _fuelType;
  final _colourController = TextEditingController();
  bool _showOptionalVehicle = false;

  // Customer Complaints (at least 1 required)
  final List<_ComplaintDraft> _complaints = [_ComplaintDraft()];

  bool _isSaving = false;

  static const List<String> _jobTypes = [
    'General Service',
    'Repair',
    'Accident',
    'Breakdown',
  ];

  static const List<String> _fuelLevels = ['E', '1/4', '1/2', '3/4', 'F'];

  static const List<String> _fuelTypes = [
    'Petrol',
    'Diesel',
    'Electric',
    'CNG',
    'Hybrid',
  ];

  static const List<String> _complaintCategories = [
    'Engine',
    'Brake',
    'Clutch',
    'Suspension',
    'Electrical',
    'AC',
    'Tyres',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    _docDate = DateTime.now();
    final shortCode = _uuid.v4().substring(0, 6).toUpperCase();
    _docNo =
        'JC-${_docDate.year}${_twoDigits(_docDate.month)}${_twoDigits(_docDate.day)}-$shortCode';
  }

  @override
  void dispose() {
    _assigneeController.dispose();
    _customerNameController.dispose();
    _mobileNoController.dispose();
    _regNoController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _odometerController.dispose();
    _variantController.dispose();
    _colourController.dispose();
    for (final c in _complaints) {
      c.dispose();
    }
    super.dispose();
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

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

  String _formatDate(DateTime date) =>
      '${_twoDigits(date.day)} ${_monthgetter(date.month)} ${date.year}';

  Future<void> _pickDeliveryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _estimatedDeliveryDate,
      firstDate: _docDate,
      lastDate: _docDate.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _estimatedDeliveryDate = picked);
    }
  }

  void _addComplaint() {
    setState(() => _complaints.add(_ComplaintDraft()));
  }

  void _removeComplaint(int index) {
    if (_complaints.length <= 1) return;
    setState(() {
      final removed = _complaints.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _submitJobCard() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final id = _uuid.v4();
      final jobCard = JobCard(
        id: id,
        docNo: _docNo,
        docDate: _docDate.toIso8601String(),
        jobType: _jobType,
        status: 'Open',
        estimatedDeliveryDate: _estimatedDeliveryDate.toIso8601String(),
        assignee: _assigneeController.text.trim(),
        customerName: _customerNameController.text.trim(),
        mobileNo: _mobileNoController.text.trim(),
        registrationNo: _regNoController.text.trim().toUpperCase(),
        make: _makeController.text.trim(),
        model: _modelController.text.trim(),
        year: _yearController.text.trim(),
        odometerReading: _odometerController.text.trim(),
        fuelLevel: _fuelLevel,
        variant: _variantController.text.trim().isEmpty
            ? null
            : _variantController.text.trim(),
        fuelType: _fuelType,
        colour: _colourController.text.trim().isEmpty
            ? null
            : _colourController.text.trim(),
        complaints: _complaints
            .map(
              (c) => Complaint(
                id: _uuid.v4(),
                category: c.category,
                description: c.descriptionController.text.trim(),
              ),
            )
            .toList(),
      );

      await FirebaseDatabase.instance
          .ref('jobcards')
          .child(id)
          .set(jobCard.toMap());

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Job Card $_docNo created')));
      Navigator.of(context).pop(jobCard);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create job card: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'NEW JOB CARD',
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
            // Job Card Header Strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'JOB CARD NO.',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _labelColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _docNo,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'DATE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _labelColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatDate(_docDate),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 1. CUSTOMER DETAILS
            _buildSectionHeader(Icons.person, 'CUSTOMER DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('FULL NAME *'),
            TextFormField(
              controller: _customerNameController,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDecoration('e.g. John Doe'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Customer name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('PHONE NUMBER *'),
            TextFormField(
              controller: _mobileNoController,
              keyboardType: TextInputType.phone,
              maxLength: 10,

              decoration: _inputDecoration('e.g. +91 98765 43210'),
              validator: (v) => (v == null || v.trim().length < 7)
                  ? 'Enter a valid phone number'
                  : null,
            ),
            const SizedBox(height: 24),

            // 2. VEHICLE DETAILS (NO INSPECTION)
            _buildSectionHeader(Icons.two_wheeler, 'VEHICLE DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('REGISTRATION NUMBER *'),
            TextFormField(
              controller: _regNoController,
              textCapitalization: TextCapitalization.characters,
              decoration: _inputDecoration('e.g. KL-07-AB-1234'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Registration number is required'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('MAKE *'),
                      TextFormField(
                        controller: _makeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration('e.g. Yamaha'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('MODEL *'),
                      TextFormField(
                        controller: _modelController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration('e.g. R15 V4'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('YEAR'),
                      TextFormField(
                        controller: _yearController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: _inputDecoration(
                          'e.g. 2023',
                        ).copyWith(counterText: ''),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('ODOMETER (KM) *'),
                      TextFormField(
                        controller: _odometerController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('e.g. 14500'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('FUEL LEVEL *'),
            Wrap(
              spacing: 8,
              children: _fuelLevels.map((level) {
                final selected = _fuelLevel == level;
                return ChoiceChip(
                  label: Text(level),
                  selected: selected,
                  selectedColor: _navy,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : _navy,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(color: selected ? _navy : _borderColor),
                  onSelected: (_) => setState(() => _fuelLevel = level),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(
                  () => _showOptionalVehicle = !_showOptionalVehicle,
                ),
                icon: Icon(
                  _showOptionalVehicle
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: _navy,
                ),
                label: const Text(
                  'Optional Vehicle Info (Variant, Fuel Type, Colour)',
                  style: TextStyle(color: _navy, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            if (_showOptionalVehicle) ...[
              const SizedBox(height: 6),
              _buildFieldLabel('VARIANT'),
              TextFormField(
                controller: _variantController,
                decoration: _inputDecoration('e.g. VXi / ABS'),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('FUEL TYPE'),
                        DropdownButtonFormField<String>(
                          value: _fuelType,
                          decoration: _inputDecoration('Select'),
                          items: _fuelTypes
                              .map(
                                (f) =>
                                    DropdownMenuItem(value: f, child: Text(f)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _fuelType = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('COLOUR'),
                        TextFormField(
                          controller: _colourController,
                          textCapitalization: TextCapitalization.words,
                          decoration: _inputDecoration('e.g. Racing Blue'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),

            // 3. JOB & DELIVERY DETAILS
            _buildSectionHeader(Icons.assignment, 'JOB & DELIVERY DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('JOB TYPE *'),
            DropdownButtonFormField<String>(
              value: _jobType,
              decoration: _inputDecoration('Select job type'),
              items: _jobTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _jobType = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('EXPECTED DELIVERY *'),
                      InkWell(
                        onTap: _pickDeliveryDate,
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: _inputDecoration('Select date'),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_formatDate(_estimatedDeliveryDate)),
                              const Icon(
                                Icons.calendar_today,
                                size: 18,
                                color: _navy,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('ASSIGNED MECHANIC'),
                      TextFormField(
                        controller: _assigneeController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration('e.g. Rahul'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 4. CUSTOMER COMPLAINTS (MULTI-ENTRY)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionHeader(Icons.build, 'CUSTOMER COMPLAINTS'),
                TextButton.icon(
                  onPressed: _addComplaint,
                  icon: const Icon(Icons.add_circle_outline, color: _navy),
                  label: const Text(
                    'Add Complaint',
                    style: TextStyle(color: _navy, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...List.generate(_complaints.length, (index) {
              final item = _complaints[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                          'COMPLAINT #${index + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        if (_complaints.length > 1)
                          IconButton(
                            onPressed: () => _removeComplaint(index),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildFieldLabel('CATEGORY *'),
                    DropdownButtonFormField<String>(
                      value: item.category,
                      decoration: _inputDecoration('Select category'),
                      items: _complaintCategories
                          .map(
                            (cat) =>
                                DropdownMenuItem(value: cat, child: Text(cat)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => item.category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('DESCRIBE THE ISSUE *'),
                    TextFormField(
                      controller: item.descriptionController,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        'Describe symptoms or specific requests...',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter the complaint details'
                          : null,
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // SUBMIT BUTTON
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _submitJobCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 2,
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
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'CREATE JOB',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.play_circle_filled, size: 22),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: _navy, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: _navy,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String text) {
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
    );
  }
}
