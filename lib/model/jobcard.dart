class Complaint {
  final String id;
  final String category;
  final String description;
  final String? technicianObservation;
  final String? diagnosis;
  final String? recommendedAction;
  final String? customerApprovalStatus;

  Complaint({
    required this.id,
    required this.category,
    required this.description,
    this.technicianObservation,
    this.diagnosis,
    this.recommendedAction,
    this.customerApprovalStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'description': description,
      'technicianObservation': technicianObservation,
      'diagnosis': diagnosis,
      'recommendedAction': recommendedAction,
      'customerApprovalStatus': customerApprovalStatus,
    };
  }

  factory Complaint.fromMap(Map<dynamic, dynamic> map) {
    return Complaint(
      id: map['id']?.toString() ?? '',
      category: map['category']?.toString() ?? 'General',
      description: map['description']?.toString() ?? '',
      technicianObservation: map['technicianObservation']?.toString(),
      diagnosis: map['diagnosis']?.toString(),
      recommendedAction: map['recommendedAction']?.toString(),
      customerApprovalStatus: map['customerApprovalStatus']?.toString(),
    );
  }
}

class StatusLog {
  final String status;
  final String remarks;
  final String updatedAt;

  StatusLog({
    required this.status,
    required this.remarks,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'status': status,
    'remarks': remarks,
    'updatedAt': updatedAt,
  };

  factory StatusLog.fromMap(Map<dynamic, dynamic> map) => StatusLog(
    status: map['status']?.toString() ?? '',
    remarks: map['remarks']?.toString() ?? '',
    updatedAt: map['updatedAt']?.toString() ?? '',
  );
}

class Job {
  final String name;
  final double price;

  Job({required this.name, this.price = 0.0});

  Map<String, dynamic> toMap() => {'name': name, 'price': price};

  factory Job.fromMap(Map<dynamic, dynamic> map) => Job(
    name: map['name']?.toString() ?? '',
    price: (map['price'] is num) ? (map['price'] as num).toDouble() : 0.0,
  );
}

class Spare {
  final String name;
  final int quantity;
  final double rate;

  Spare({required this.name, this.quantity = 1, this.rate = 0.0});

  Map<String, dynamic> toMap() => {
    'name': name,
    'quantity': quantity,
    'rate': rate,
  };

  factory Spare.fromMap(Map<dynamic, dynamic> map) => Spare(
    name: map['name']?.toString() ?? '',
    quantity: (map['quantity'] is num) ? (map['quantity'] as num).toInt() : 1,
    rate: (map['rate'] is num) ? (map['rate'] as num).toDouble() : 0.0,
  );
}

class JobCard {
  final String id;
  final String docNo;
  final String docDate;
  final String jobType;
  final String status;
  final String? repairRemarks;
  final List<StatusLog> statusHistory;
  final String estimatedDeliveryDate;
  final String? deliveredDate;
  final String assignee;

  // Customer Details
  final String customerName;
  final String mobileNo;

  // Vehicle Details (excluding inspection)
  final String registrationNo;
  final String make;
  final String model;
  final String year;
  final String odometerReading;
  final String fuelLevel;
  final String? variant;
  final String? fuelType;
  final String? colour;

  // Complaints & Work Items
  final List<Complaint> complaints;
  final List<Job> jobs;
  final List<Spare> spares;

  bool get isCompleted => status.toLowerCase() == 'completed';

  JobCard({
    required this.id,
    required this.docNo,
    required this.docDate,
    required this.jobType,
    this.status = 'Open',
    this.repairRemarks,
    this.statusHistory = const [],
    required this.estimatedDeliveryDate,
    this.deliveredDate,
    required this.assignee,
    required this.customerName,
    required this.mobileNo,
    required this.registrationNo,
    required this.make,
    required this.model,
    required this.year,
    required this.odometerReading,
    required this.fuelLevel,
    this.variant,
    this.fuelType,
    this.colour,
    required this.complaints,
    this.jobs = const [],
    this.spares = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'docNo': docNo,
      'docDate': docDate,
      'jobType': jobType,
      'status': status,
      'repairRemarks': repairRemarks,
      'statusHistory': statusHistory.map((s) => s.toMap()).toList(),
      'estimatedDeliveryDate': estimatedDeliveryDate,
      'deliveredDate': deliveredDate,
      'assignee': assignee,
      'customerName': customerName,
      'mobileNo': mobileNo,
      'registrationNo': registrationNo,
      'make': make,
      'model': model,
      'year': year,
      'odometerReading': odometerReading,
      'fuelLevel': fuelLevel,
      'variant': variant,
      'fuelType': fuelType,
      'colour': colour,
      'complaints': complaints.map((c) => c.toMap()).toList(),
      'jobs': jobs.map((j) => j.toMap()).toList(),
      'spares': spares.map((s) => s.toMap()).toList(),
    };
  }

  factory JobCard.fromMap(Map<dynamic, dynamic> map) {
    final rawComplaints = map['complaints'] as List<dynamic>? ?? [];
    final rawStatusHistory = map['statusHistory'] as List<dynamic>? ?? [];
    final rawJobs = map['jobs'] as List<dynamic>? ?? [];
    final rawSpares = map['spares'] as List<dynamic>? ?? [];

    return JobCard(
      id: map['id']?.toString() ?? '',
      docNo: map['docNo']?.toString() ?? '',
      docDate: map['docDate']?.toString() ?? '',
      jobType: map['jobType']?.toString() ?? 'General Service',
      status: map['status']?.toString() ?? 'Open',
      repairRemarks: map['repairRemarks']?.toString(),
      statusHistory: rawStatusHistory
          .map((e) => StatusLog.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
      estimatedDeliveryDate: map['estimatedDeliveryDate']?.toString() ?? '',
      deliveredDate: map['deliveredDate']?.toString(),
      assignee: map['assignee']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      mobileNo: map['mobileNo']?.toString() ?? '',
      registrationNo: map['registrationNo']?.toString() ?? '',
      make: map['make']?.toString() ?? '',
      model: map['model']?.toString() ?? '',
      year: map['year']?.toString() ?? '',
      odometerReading: map['odometerReading']?.toString() ?? '',
      fuelLevel: map['fuelLevel']?.toString() ?? '1/2',
      variant: map['variant']?.toString(),
      fuelType: map['fuelType']?.toString(),
      colour: map['colour']?.toString(),
      complaints: rawComplaints
          .map((e) => Complaint.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
      jobs: rawJobs
          .map((e) => Job.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
      spares: rawSpares
          .map((e) => Spare.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
    );
  }
}

class Bill {
  final String id;
  final String billNo;
  final String billDate;
  final String jobCardId;
  final String jobCardDocNo;
  final String customerName;
  final String mobileNo;
  final String registrationNo;
  final String vehicleSummary;
  final List<Job> jobs;
  final List<Spare> spares;
  final double laborTotal;
  final double sparesTotal;
  final double discount;
  final double taxAmount;
  final double grandTotal;
  final String paymentMode; // Cash, Card, UPI
  final String? paymentRef;
  final double paidAmount;
  final double balanceDue;
  final String paymentStatus; // Paid, Partial, Unpaid
  final String? remarks;

  Bill({
    required this.id,
    required this.billNo,
    required this.billDate,
    required this.jobCardId,
    required this.jobCardDocNo,
    required this.customerName,
    required this.mobileNo,
    required this.registrationNo,
    required this.vehicleSummary,
    required this.jobs,
    required this.spares,
    required this.laborTotal,
    required this.sparesTotal,
    this.discount = 0.0,
    this.taxAmount = 0.0,
    required this.grandTotal,
    required this.paymentMode,
    this.paymentRef,
    required this.paidAmount,
    required this.balanceDue,
    required this.paymentStatus,
    this.remarks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'billNo': billNo,
      'billDate': billDate,
      'jobCardId': jobCardId,
      'jobCardDocNo': jobCardDocNo,
      'customerName': customerName,
      'mobileNo': mobileNo,
      'registrationNo': registrationNo,
      'vehicleSummary': vehicleSummary,
      'jobs': jobs.map((j) => j.toMap()).toList(),
      'spares': spares.map((s) => s.toMap()).toList(),
      'laborTotal': laborTotal,
      'sparesTotal': sparesTotal,
      'discount': discount,
      'taxAmount': taxAmount,
      'grandTotal': grandTotal,
      'paymentMode': paymentMode,
      'paymentRef': paymentRef,
      'paidAmount': paidAmount,
      'balanceDue': balanceDue,
      'paymentStatus': paymentStatus,
      'remarks': remarks,
    };
  }

  factory Bill.fromMap(Map<dynamic, dynamic> map) {
    final rawJobs = map['jobs'] as List<dynamic>? ?? [];
    final rawSpares = map['spares'] as List<dynamic>? ?? [];

    double toDouble(dynamic val) => (val is num) ? val.toDouble() : 0.0;

    return Bill(
      id: map['id']?.toString() ?? '',
      billNo: map['billNo']?.toString() ?? '',
      billDate: map['billDate']?.toString() ?? '',
      jobCardId: map['jobCardId']?.toString() ?? '',
      jobCardDocNo: map['jobCardDocNo']?.toString() ?? '',
      customerName: map['customerName']?.toString() ?? '',
      mobileNo: map['mobileNo']?.toString() ?? '',
      registrationNo: map['registrationNo']?.toString() ?? '',
      vehicleSummary: map['vehicleSummary']?.toString() ?? '',
      jobs: rawJobs
          .map((e) => Job.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
      spares: rawSpares
          .map((e) => Spare.fromMap(Map<dynamic, dynamic>.from(e)))
          .toList(),
      laborTotal: toDouble(map['laborTotal']),
      sparesTotal: toDouble(map['sparesTotal']),
      discount: toDouble(map['discount']),
      taxAmount: toDouble(map['taxAmount']),
      grandTotal: toDouble(map['grandTotal']),
      paymentMode: map['paymentMode']?.toString() ?? 'Cash',
      paymentRef: map['paymentRef']?.toString(),
      paidAmount: toDouble(map['paidAmount']),
      balanceDue: toDouble(map['balanceDue']),
      paymentStatus: map['paymentStatus']?.toString() ?? 'Paid',
      remarks: map['remarks']?.toString(),
    );
  }
}
