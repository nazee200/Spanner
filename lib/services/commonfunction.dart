import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';

DatabaseReference ref = FirebaseDatabase.instance.ref();
String formatIsoDate(String iso) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  final d = parsed.day.toString().padLeft(2, '0');
  final m = parsed.month.toString().padLeft(2, '0');
  return '$d $monthgetter(m) ${parsed.year}';
}

String monthgetter(int n) {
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
