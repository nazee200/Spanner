import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';
import 'package:uuid/v1.dart';

DatabaseReference ref = FirebaseDatabase.instance.ref();

Future<List<Map<String, dynamic>>> getDocno(String tablename) async {
  String docPrefix = '';
  String docSuffix = '';
  int docPeriodicNo = 0;
  String docno = '';
  final snapshot = await ref
      .child(tablename)
      .orderByChild('DocPeriodicNo')
      .limitToLast(1)
      .get();

  if (snapshot.exists) {
    final data = snapshot.value as Map;

    data.forEach((key, value) {
      final data = value as Map;

      docPeriodicNo = data['DocPeriodicNo'];
      docPrefix = data['DocPrefix']!;
      docSuffix = data['DocSuffix']!;
      docno = data['DocNo']!;
    });

    return [
      {'status': 200},
      {'message': 'success'},
      {'DocPeriodicNo': docPeriodicNo + 1},
      {'DocPrefix': docPrefix},
      {'DocSuffix': docSuffix},
      {'DocNo': 'SPN ${docPeriodicNo + 1}'},
    ];
  }

  return [
    {'status': 404},
    {'message': 'Issue while generatin DocNo'},
  ];
}

String getID() {
  Uuid uuid = Uuid();
  String v4 = uuid.v4();
  return v4;
}
