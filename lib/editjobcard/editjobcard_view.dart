import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../model/jobcard.dart';

class _EditableComplaint {
  final String id;
  String category;
  final TextEditingController descriptionController;
  final TextEditingController observationController;
  final TextEditingController diagnosisController;

  _EditableComplaint({
    required this.id,
    required this.category,
    String description = '',
    String observation = '',
    String diagnosis = '',
  }) : descriptionController = TextEditingController(text: description),
       observationController = TextEditingController(text: observation),
       diagnosisController = TextEditingController(text: diagnosis);

  void dispose() {
    descriptionController.dispose();
    observationController.dispose();
    diagnosisController.dispose();
  }
}

class EditJobCardScreen extends StatefulWidget {
  final JobCard jobCard;

  const EditJobCardScreen({super.key, required this.jobCard});

  @override
  State<EditJobCardScreen> createState() => _EditJobCardScreenState();
}

class _EditJobCardScreenState extends State<EditJobCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  static const Color _navy = Color(0xFF0A2458);
  static const Color _bgColor = Color(0xFFF8FAFC);
  static const Color _labelColor = Color(0xFF475569);
  static const Color _borderColor = Color(0xFFE2E8F0);

  late String _status;
  late String _jobType;
  late DateTime _estimatedDeliveryDate;
  late String _fuelLevel;
  String? _fuelType;

  final _remarksController = TextEditingController();
  final _assigneeController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _regNoController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _odometerController = TextEditingController();
  final _variantController = TextEditingController();
  final _colourController = TextEditingController();

  late List<_EditableComplaint> _complaints;
  bool _isSaving = false;

  bool get _isLocked => widget.jobCard.isCompleted;

  static const List<String> _statusOptions = [
    'Open',
    'Work In Progress',
    'Parts Pending',
    'Completed',
    'Delivered',
    'Cancelled',
  ];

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
    final jc = widget.jobCard;
    _status = _statusOptions.contains(jc.status) ? jc.status : 'Open';
    _jobType = _jobTypes.contains(jc.jobType) ? jc.jobType : 'General Service';
    _estimatedDeliveryDate =
        DateTime.tryParse(jc.estimatedDeliveryDate) ??
        DateTime.now().add(const Duration(days: 1));
    _fuelLevel = _fuelLevels.contains(jc.fuelLevel) ? jc.fuelLevel : '1/2';
    _fuelType = _fuelTypes.contains(jc.fuelType) ? jc.fuelType : null;

    _remarksController.text = jc.repairRemarks ?? '';
    _assigneeController.text = jc.assignee;
    _customerNameController.text = jc.customerName;
    _mobileNoController.text = jc.mobileNo;
    _regNoController.text = jc.registrationNo;
    _makeController.text = jc.make;
    _modelController.text = jc.model;
    _yearController.text = jc.year;
    _odometerController.text = jc.odometerReading;
    _variantController.text = jc.variant ?? '';
    _colourController.text = jc.colour ?? '';

    _complaints = jc.complaints.isNotEmpty
        ? jc.complaints
              .map(
                (c) => _EditableComplaint(
                  id: c.id.isEmpty ? _uuid.v4() : c.id,
                  category: _complaintCategories.contains(c.category)
                      ? c.category
                      : 'General',
                  description: c.description,
                  observation: c.technicianObservation ?? '',
                  diagnosis: c.diagnosis ?? '',
                ),
              )
              .toList()
        : [_EditableComplaint(id: _uuid.v4(), category: 'General')];
  }

  @override
  void dispose() {
    _remarksController.dispose();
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

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String _formatIsoDate(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return _formatDate(parsed);
  }

  Future<void> _pickDeliveryDate() async {
    if (_isLocked) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _estimatedDeliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _estimatedDeliveryDate = picked);
    }
  }

  void _addComplaint() {
    if (_isLocked) return;
    setState(
      () => _complaints.add(
        _EditableComplaint(id: _uuid.v4(), category: 'General'),
      ),
    );
  }

  void _removeComplaint(int index) {
    if (_isLocked || _complaints.length <= 1) return;
    setState(() {
      final removed = _complaints.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _saveChanges() async {
    if (_isLocked) return;
    if (!_formKey.currentState!.validate()) return;

    final statusChanged = _status != widget.jobCard.status;
    final remarks = _remarksController.text.trim();

    if (statusChanged && _status == 'Completed') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Mark as Completed?'),
          content: const Text(
            'Once a job card is marked Completed, it will be locked and cannot be opened for editing.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _navy,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Confirm & Lock'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    setState(() => _isSaving = true);

    try {
      final updatedHistory = List<StatusLog>.from(widget.jobCard.statusHistory);
      if (statusChanged || remarks.isNotEmpty) {
        updatedHistory.add(
          StatusLog(
            status: _status,
            remarks: remarks,
            updatedAt: DateTime.now().toIso8601String(),
          ),
        );
      }

      final updatedCard = JobCard(
        id: widget.jobCard.id,
        docNo: widget.jobCard.docNo,
        docDate: widget.jobCard.docDate,
        jobType: _jobType,
        status: _status,
        repairRemarks: remarks.isEmpty ? null : remarks,
        statusHistory: updatedHistory,
        estimatedDeliveryDate: _estimatedDeliveryDate.toIso8601String(),
        deliveredDate: _status == 'Delivered'
            ? (widget.jobCard.deliveredDate ?? DateTime.now().toIso8601String())
            : widget.jobCard.deliveredDate,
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
                id: c.id,
                category: c.category,
                description: c.descriptionController.text.trim(),
                technicianObservation:
                    c.observationController.text.trim().isEmpty
                    ? null
                    : c.observationController.text.trim(),
                diagnosis: c.diagnosisController.text.trim().isEmpty
                    ? null
                    : c.diagnosisController.text.trim(),
              ),
            )
            .toList(),
        jobs: widget.jobCard.jobs,
        spares: widget.jobCard.spares,
      );

      // Save updated job card & status inside the 'jobcards' node
      await FirebaseDatabase.instance
          .ref('jobcards')
          .child(widget.jobCard.id)
          .update(updatedCard.toMap());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _status == 'Completed'
                ? 'Job Card ${updatedCard.docNo} marked Completed & locked'
                : 'Job Card ${updatedCard.docNo} updated',
          ),
        ),
      );
      Navigator.of(context).pop(updatedCard);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update job card: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final jc = widget.jobCard;
    final statusChanged = _status != jc.status;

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
        title: Text(
          _isLocked ? 'JOB CARD (LOCKED)' : 'EDIT JOB CARD',
          style: const TextStyle(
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
            if (_isLocked) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, color: Color(0xFF166534)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This job card is Completed and locked. No further edits can be made.',
                        style: TextStyle(
                          color: Color(0xFF166534),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Header Info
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
                        jc.docNo,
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
                        'CREATED DATE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _labelColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatIsoDate(jc.docDate),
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

            // 1. STATUS & REMARKS
            _buildSectionHeader(Icons.sync_alt, 'STATUS & REMARKS'),
            const SizedBox(height: 12),
            _buildFieldLabel('JOB STATUS *'),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: _inputDecoration('Select status'),
              items: _statusOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: _isLocked
                  ? null
                  : (v) {
                      if (v != null) setState(() => _status = v);
                    },
            ),
            const SizedBox(height: 14),
            _buildFieldLabel(
              statusChanged
                  ? 'STATUS CHANGE REMARKS *'
                  : 'REPAIR / STATUS REMARKS',
            ),
            TextFormField(
              controller: _remarksController,
              enabled: !_isLocked,
              maxLines: 3,
              decoration: _inputDecoration(
                'Enter remarks for this status update or repair...',
              ),
              validator: (v) {
                if (statusChanged && (v == null || v.trim().isEmpty)) {
                  return 'Please enter remarks when changing status';
                }
                return null;
              },
            ),

            if (jc.statusHistory.isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildFieldLabel('STATUS HISTORY'),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderColor),
                ),
                child: Column(
                  children: jc.statusHistory.reversed.map((log) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 8, color: _navy),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${log.status} • ${_formatIsoDate(log.updatedAt)}',
                                  style: const TextStyle(
                                    color: _navy,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (log.remarks.isNotEmpty)
                                  Text(
                                    log.remarks,
                                    style: const TextStyle(
                                      color: _labelColor,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 24),

            // 2. CUSTOMER DETAILS
            _buildSectionHeader(Icons.person, 'CUSTOMER DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('FULL NAME *'),
            TextFormField(
              controller: _customerNameController,
              enabled: !_isLocked,
              decoration: _inputDecoration('e.g. John Doe'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Customer name is required'
                  : null,
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('PHONE NUMBER *'),
            TextFormField(
              controller: _mobileNoController,
              enabled: !_isLocked,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('e.g. +91 98765 43210'),
              validator: (v) => (v == null || v.trim().length < 7)
                  ? 'Enter a valid phone number'
                  : null,
            ),
            const SizedBox(height: 24),

            // 3. VEHICLE DETAILS
            _buildSectionHeader(Icons.two_wheeler, 'VEHICLE DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('REGISTRATION NUMBER *'),
            TextFormField(
              controller: _regNoController,
              enabled: !_isLocked,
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
                        enabled: !_isLocked,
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
                        enabled: !_isLocked,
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
                        enabled: !_isLocked,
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
                        enabled: !_isLocked,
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
                  onSelected: _isLocked
                      ? null
                      : (_) => setState(() => _fuelLevel = level),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 4. JOB & DELIVERY DETAILS
            _buildSectionHeader(Icons.assignment, 'JOB & DELIVERY DETAILS'),
            const SizedBox(height: 12),
            _buildFieldLabel('JOB TYPE *'),
            DropdownButtonFormField<String>(
              value: _jobType,
              decoration: _inputDecoration('Select job type'),
              items: _jobTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: _isLocked
                  ? null
                  : (v) {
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
                        enabled: !_isLocked,
                        decoration: _inputDecoration('e.g. Rahul'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 5. CUSTOMER COMPLAINTS & DIAGNOSIS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionHeader(Icons.build, 'COMPLAINTS & DIAGNOSIS'),
                if (!_isLocked)
                  TextButton.icon(
                    onPressed: _addComplaint,
                    icon: const Icon(Icons.add_circle_outline, color: _navy),
                    label: const Text(
                      'Add Complaint',
                      style: TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w700,
                      ),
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
                        if (!_isLocked && _complaints.length > 1)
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
                      onChanged: _isLocked
                          ? null
                          : (v) {
                              if (v != null) setState(() => item.category = v);
                            },
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('COMPLAINT DESCRIPTION *'),
                    TextFormField(
                      controller: item.descriptionController,
                      enabled: !_isLocked,
                      maxLines: 2,
                      decoration: _inputDecoration('Describe the issue...'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please enter the complaint details'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('TECHNICIAN OBSERVATION'),
                    TextFormField(
                      controller: item.observationController,
                      enabled: !_isLocked,
                      maxLines: 2,
                      decoration: _inputDecoration('Optional observation...'),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel('DIAGNOSIS'),
                    TextFormField(
                      controller: item.diagnosisController,
                      enabled: !_isLocked,
                      maxLines: 2,
                      decoration: _inputDecoration('Optional diagnosis...'),
                    ),
                  ],
                ),
              );
            }),

            if (!_isLocked) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveChanges,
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
                      : const Text(
                          'UPDATE JOB CARD',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                ),
              ),
            ],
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
