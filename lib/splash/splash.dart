import 'dart:async';
import 'package:flutter/material.dart';
import 'package:spanner/login/login.dart';
import 'package:spanner/services/globalvariables.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  void initState() {}

  void _goToLogin(context) async {
    await Future.delayed(const Duration(seconds: 3));

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => SpannerLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    _goToLogin(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [firstColor, Colors.blue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Stack(
              children: [
                // Container(
                //   height: 300,
                //   width: 400,
                //   decoration: BoxDecoration(color: Colors.white),
                // ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.build,
                        size: 40,
                        color: Color(0xFF2F5BFF),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      "SPANNER",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 6,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(width: 40, height: 2, color: Colors.white70),

                    const Spacer(),

                    const Text(
                      "POWERED BY LIGHTNING SOLUTION",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// child: Padding(
//   padding: const EdgeInsets.all(18),
//   child: Image.asset("assets/spanner.png"),
// ),
