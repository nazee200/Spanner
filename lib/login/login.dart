import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spanner/forgotpassword/forgotpassword.dart';

import 'package:spanner/services/globalvariables.dart';
import 'package:spanner/signup/signup.dart';

import 'package:firebase_database/firebase_database.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:spanner/workshopdashboard/workshopdashboard.dart';

const String _kRememberMe = 'remember_me';

/// Call this from your Logout button so the app does not auto login again.
Future<void> clearRememberedLogin() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kRememberMe, false);
  await prefs.remove('password');
}

class SpannerLoginScreen extends StatefulWidget {
  const SpannerLoginScreen({super.key});

  @override
  State<SpannerLoginScreen> createState() => _SpannerLoginScreenState();
}

class _SpannerLoginScreenState extends State<SpannerLoginScreen> {
  final TextEditingController emailid = TextEditingController();
  final TextEditingController password = TextEditingController();

  bool rememberMe = false;
  bool checkingSavedLogin = true; // true while we try the saved login
  bool loggingIn = false;

  @override
  void initState() {
    super.initState();
    _tryAutoLogin();
  }

  @override
  void dispose() {
    emailid.dispose();
    password.dispose();
    super.dispose();
  }

  /// If "Remember me" was ticked last time, sign in without showing the form.
  Future<void> _tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getBool(_kRememberMe) ?? false;
    final savedEmail = prefs.getString('email');
    final savedPassword = prefs.getString('password');

    if (remembered && savedEmail != null && savedPassword != null) {
      emailid.text = savedEmail;
      password.text = savedPassword;
      rememberMe = true;

      final ok = await LoginUser(savedEmail, savedPassword, silent: true);
      if (ok) return; // already navigated to the dashboard
    }

    if (mounted) setState(() => checkingSavedLogin = false);
  }

  Future<void> _onLoginPressed() async {
    if (loggingIn) return;
    setState(() => loggingIn = true);
    await LoginUser(emailid.text.trim(), password.text);
    if (mounted) setState(() => loggingIn = false);
  }

  @override
  Widget build(BuildContext context) {
    if (checkingSavedLogin) {
      return const Scaffold(
        backgroundColor: Color(0xFFF3F5F8),
        body: Center(child: CircularProgressIndicator()),
      );
    }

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
                  keyboardType: TextInputType.emailAddress,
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

                const SizedBox(height: 12),

                // 🔹 Remember me
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => setState(() => rememberMe = !rememberMe),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: rememberMe,
                          activeColor: const Color(0xFF1F4FBF),
                          onChanged: (v) =>
                              setState(() => rememberMe = v ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "REMEMBER ME",
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: loggingIn ? null : _onLoginPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F4FBF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 4,
                    ),
                    child: loggingIn
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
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
                              Icon(
                                Icons.arrow_forward,
                                size: 18,
                                color: Colors.white,
                              ),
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

  /// Returns true when the user was signed in and the dashboard was opened.
  /// [silent] = true is used for auto login: no snackbars on failure.
  Future<bool> LoginUser(
    String email,
    String password, {
    bool silent = false,
  }) async {
    try {
      DatabaseReference ref = FirebaseDatabase.instance.ref();

      final snapshot = await ref
          .child('user data')
          .orderByChild('email')
          .equalTo(email)
          .get();

      if (!snapshot.exists) {
        if (!silent) _showMessage("User not found");
        return false;
      }

      final data = snapshot.value as Map;

      Map? matchedUser;
      for (final value in data.values) {
        final user = value as Map;
        if (user['password'].toString() == password) {
          matchedUser = user;
          break;
        }
      }

      if (matchedUser == null) {
        if (!silent) _showMessage("Invalid email or password");
        return false;
      }

      await saveLogin(matchedUser, rememberMe);

      if (!mounted) return true;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => WorkshopDashboard()),
      );
      return true;
    } catch (e) {
      // e.g. no internet during auto login: just show the login form
      if (!silent) _showMessage("Could not log in. Check your connection.");
      return false;
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<String> getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    print('dir $dir');
    return "${dir.path}/logindetails.txt";
  }

  Future<void> writeData(Map data) async {
    final path = await getFilePath();
    print(path);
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

  /// Saves the signed in user's details. The password (and the auto login
  /// flag) is only kept when "Remember me" is ticked.
  Future<void> saveLogin(Map user, bool remember) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('email', user['email'].toString());
    await prefs.setString('workshopname', user['workshopname'].toString());
    await prefs.setString('ownername', user['ownername'].toString());
    await prefs.setString('mobileno', user['mobileno'].toString());

    if (remember) {
      await prefs.setString('password', user['password'].toString());
      await prefs.setBool(_kRememberMe, true);
    } else {
      await prefs.remove('password');
      await prefs.setBool(_kRememberMe, false);
    }
  }

  Future<String?> getLogin(String data) async {
    final prefs = await SharedPreferences.getInstance();
    final storeddata = prefs.getString(data);

    return storeddata;
  }
}
