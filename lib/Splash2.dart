import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /// Logo (CENTER)
              Image.asset(
                '../images/logo.png',
                height: 140,
                width: 140,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 48),

              /// Google Button
              _AuthButton(
                text: 'Sign in with Google',
                color: const Color(0xFF34A853),
                textColor: Colors.white,
                icon: Icons.g_mobiledata,
                onPressed: () {},
              ),

              const SizedBox(height: 12),

              /// Apple Button
              _AuthButton(
                text: 'Sign in with Apple',
                color: Colors.black,
                textColor: Colors.white,
                icon: Icons.apple,
                onPressed: () {},
              ),

              const SizedBox(height: 12),

              /// Facebook Button
              _AuthButton(
                text: 'Sign in with Facebook',
                color: const Color(0xFF1877F2),
                textColor: Colors.white,
                icon: Icons.facebook,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthButton extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  final IconData icon;
  final VoidCallback onPressed;

  const _AuthButton({
    required this.text,
    required this.color,
    required this.textColor,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: textColor),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
