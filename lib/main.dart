import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:spanner/customer/customer_master.dart';
import 'package:spanner/editjobcard/edijobcard_view.dart';
import 'package:spanner/firebase_options.dart';
import 'package:spanner/home/home.dart';
import 'package:spanner/joborder/joborder_original_view.dart';
import 'package:spanner/joborder/joborder_view.dart';
import 'package:spanner/joborderlistview/joborderlist_view.dart';
import 'package:spanner/login/login.dart';
import 'package:spanner/services/databaseconnection.dart';
import 'package:spanner/settings/settings.dart';
import 'package:spanner/splash/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: SplashScreen());
  }
}
