import 'dart:async';
import 'package:flutter/material.dart';
import 'Login.dart'; // Your Login screen (make sure Login.dart is implemented)

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Timer for 3 seconds before navigating to the login screen
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()), // Navigates to LoginScreen
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display the logo
            SizedBox(
              width: 220,
              height: 220,
              child: Image.asset(
                '../images/logo.gif', // Corrected logo path based on pubspec.yaml
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'VLag',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF61BF7C),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'your digital identity',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
