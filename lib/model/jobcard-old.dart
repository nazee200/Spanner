class JobCard {
  String customerName;
  String mobileNo;
  String vehicleDetails;
  String status;
  int year;
  String model;
  String fuelLevel;
  String docNo;
  String docDate;
  String estimatedDeliveryDate;
  String deliveredDate;
  String assignee;
  List<Job> jobs;
  List<Spare> spares;

  JobCard({
    required this.customerName,
    required this.mobileNo,
    required this.vehicleDetails,
    required this.status,
    required this.year,
    required this.model,
    required this.fuelLevel,
    required this.docNo,
    required this.docDate,
    required this.estimatedDeliveryDate,
    required this.deliveredDate,
    required this.assignee,
    required this.jobs,
    required this.spares,
  });

  factory JobCard.fromMap(Map<String, dynamic> map) {
    return JobCard(
      customerName: map['customerName'],
      mobileNo: map['mobileNo'],
      vehicleDetails: map['vehicleDetails'],
      status: map['status'],
      year: map['year'],
      model: map['model'],
      fuelLevel: map['fuelLevel'],
      docNo: map['docNo'],
      docDate: map['docDate'],
      estimatedDeliveryDate: map['estimatedDeliveryDate'],
      deliveredDate: map['deliveredDate'],
      assignee: map['assignee'],
      jobs: List<Job>.from(map['jobs'].map((x) => Job.fromMap(x))),
      spares: List<Spare>.from(map['spares'].map((x) => Spare.fromMap(x))),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'mobileNo': mobileNo,
      'vehicleDetails': vehicleDetails,
      'status': status,
      'year': year,
      'model': model,
      'fuelLevel': fuelLevel,
      'docNo': docNo,
      'docDate': docDate,
      'estimatedDeliveryDate': estimatedDeliveryDate,
      'deliveredDate': deliveredDate,
      'assignee': assignee,
      'jobs': jobs.map((e) => e.toMap()).toList(),
      'spares': spares.map((e) => e.toMap()).toList(),
    };
  }
}

class Job {
  String voiceNotes;
  String issue;
  String status;
  String image;

  Job({
    required this.voiceNotes,
    required this.issue,
    required this.status,
    required this.image,
  });

  factory Job.fromMap(Map<String, dynamic> map) {
    return Job(
      voiceNotes: map['voiceNotes'],
      issue: map['issue'],
      status: map['status'],
      image: map['image'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'voiceNotes': voiceNotes,
      'issue': issue,
      'status': status,
      'image': image,
    };
  }
}

class Spare {
  String itemName;
  double amount;
  String remarks;

  Spare({required this.itemName, required this.amount, required this.remarks});

  factory Spare.fromMap(Map<String, dynamic> map) {
    return Spare(
      itemName: map['itemName'],
      amount: (map['amount'] as num).toDouble(),
      remarks: map['remarks'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'itemName': itemName, 'amount': amount, 'remarks': remarks};
  }
}
