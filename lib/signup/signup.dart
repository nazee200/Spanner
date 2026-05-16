import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:spanner/login/login.dart';

class WorkshopSignupScreen extends StatelessWidget {
  WorkshopSignupScreen({super.key});
  final TextEditingController password = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController workshopname = TextEditingController();
  final TextEditingController ownername = TextEditingController();
  final TextEditingController mobileno = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              /// 🔹 Logo Circle
              Container(
                height: 55,
                width: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6EDFF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.build, color: Color(0xFF3F6AE0)),
              ),

              const SizedBox(height: 10),

              /// 🔹 SPANNER small label
              const Text(
                "SPANNER",
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2,
                  color: Color(0xFF7FA1D9),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              /// 🔹 Title
              const Text(
                "Workshop Signup",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4FBF),
                ),
              ),

              const SizedBox(height: 8),

              /// 🔹 Subtitle
              // const Text(
              //   "Join the elegant network for\nprofessional motorcycle mechanics.",
              //   textAlign: TextAlign.center,
              //   style: TextStyle(color: Colors.grey, fontSize: 13),
              // ),

              //   const SizedBox(height: 30),

              /// 🔹 Workshop Name
              _label("WORKSHOP NAME"),
              _input("Enter Workshop Name", workshopname),

              const SizedBox(height: 16),

              /// 🔹 Owner Name
              _label("OWNER NAME"),
              _input("Enter Owner Name", ownername),

              const SizedBox(height: 16),

              /// 🔹 Mobile NO
              _label("MOBILE NO"),
              _input("Enter Mobile No", mobileno),

              const SizedBox(height: 16),

              /// 🔹 Email
              _label("EMAIL ADDRESS"),
              _input("Enter Email Address", email),

              const SizedBox(height: 16),

              /// 🔹 Password
              _label("PASSWORD"),
              TextField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: "Enter Password",
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: const InkWell(
                    child: Icon(Icons.visibility_outlined),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// 🔹 Create Account Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4E73F8), Color(0xFF3F6AE0)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      saveUser(
                        email.text,
                        password.text,
                        ownername.text,
                        workshopname.text,
                        mobileno.text,
                        context,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      "Create Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              /// 🔹 Login Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account? ",
                    style: TextStyle(color: Colors.grey),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => SpannerLoginScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Color(0xFF1F4FBF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Label Widget
  static Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1,
          color: Colors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// 🔹 Input Widget
  static Widget _input(String hint, TextEditingController txtcontroller) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: TextField(
        controller: txtcontroller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Future<void> saveUser(
    String email,
    String password,
    String ownername,
    String workshopname,
    String mobileno,
    BuildContext context,
  ) async {
    print('$email $password $ownername $workshopname $mobileno');

    if (workshopname.trim().isEmpty ||
        ownername.trim().isEmpty ||
        mobileno.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kindly Provide all the data")),
      );
      return;
    }

    DatabaseReference ref = FirebaseDatabase.instance.ref();

    final snapshot = await ref
        .child('user data')
        .orderByChild('email')
        .equalTo(email)
        .get();
    if (!context.mounted) return;

    if (snapshot.exists) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Email already exists")));
      return;
    }

    await ref.child('user data').push().set({
      "email": email,
      "password": password,
      "ownername": ownername,
      "workshopname": workshopname,
      "mobileno": mobileno,
    });
    if (!context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("User Created Successfully")));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => SpannerLoginScreen()),
    );
  }
}
