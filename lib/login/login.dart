import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spanner/forgotpassword/forgotpassword.dart';

import 'package:spanner/services/globalvariables.dart';
import 'package:spanner/signup/signup.dart';

import 'package:firebase_database/firebase_database.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:spanner/workshopdashboard/workshopdashboard.dart';

class SpannerLoginScreen extends StatelessWidget {
  SpannerLoginScreen({super.key});

  final TextEditingController emailid = TextEditingController();
  final TextEditingController password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Center(
                  child: Column(
                    children: [
                      Text(
                        "WORKSHOP MANAGEMENT",
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 2,
                          color: Color(0xFF7FA1D9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "SPANNER",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: firstColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                const Text(
                  "EMAIL OR USERNAME",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: emailid,
                  decoration: InputDecoration(
                    hintText: "Email",
                    prefixIcon: const Icon(Icons.person_outline),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "PASSWORD",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: "••••••••",
                    prefixIcon: const Icon(Icons.lock_outline),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      LoginUser(emailid.text, password.text, context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F4FBF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 4,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "LOGIN",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "FORGOT PASSWORD?",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1F4FBF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                ConstrainedBox(constraints: BoxConstraints(minHeight: 50)),
                // 🔹 Create Account
                Center(
                  child: Column(
                    children: [
                      Text(
                        "New to the shop?",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => WorkshopSignupScreen(),
                            ),
                          );
                        },
                        child: Text(
                          "CREATE ACCOUNT",
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1F4FBF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                /// 🔹 Footer Version
                const Center(
                  child: Text(
                    "SPANNER WORKSHOP SYSTEMS  v.0.4.0",
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> LoginUser(
    String email,
    String password,
    BuildContext context,
  ) async {
    DatabaseReference ref = FirebaseDatabase.instance.ref();

    final snapshot = await ref
        .child('user data')
        .orderByChild('email')
        .equalTo(email)
        .get();

    if (snapshot.exists) {
      final data = snapshot.value as Map;
      // print(snapshot.value);
      // print(snapshot.value.runtimeType);
      bool isValidUser = false;
      // writeData(data);`

      data.forEach((key, value) {
        print('$key $value');
        final user = value as Map;

        if (user['password'] == password) {
          isValidUser = true;
        }
      });

      // print(readData());
      if (isValidUser) {
        //print('hi');

        await saveLogin(data);
        // print('hi2');
        // print('email ${await getLogin('email')}');
        // print('pasword ${await getLogin('password')}');
        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => WorkshopDashboard()),
        );
      } else {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid email or password")),
        );
      }
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("User not found")));
    }
  }

  Future<String> getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return "${dir.path}/logindetails.txt";
  }

  Future<void> writeData(Map data) async {
    final path = await getFilePath();
    final file = File(path);
    await file.writeAsString(data.toString());
  }

  Future<String> readData() async {
    final path = await getFilePath();
    final file = File(path);

    if (await file.exists()) {
      return await file.readAsString();
    }
    return "";
  }

  Future<void> saveLogin(Map data) async {
    final prefs = await SharedPreferences.getInstance();
    data.forEach((key, value) async {
      final user = value as Map;
      // print("${user['email']},${user['password']},${user['mobileno']}");
      //if (user['email'] || user['email'] || user['email'])

      await prefs.setString('email', user['email']!);
      await prefs.setString('workshopname', user['workshopname']!);
      await prefs.setString('ownername', user['ownername']!);
      await prefs.setString('password', user['password']!.toString());
      await prefs.setString('mobileno', user['mobileno']!.toString());
    });
  }

  Future<String?> getLogin(String data) async {
    final prefs = await SharedPreferences.getInstance();
    final storeddata = prefs.getString(data);

    return storeddata;
  }
}
