import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart'; // Add this
import 'MainScreen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 700) {
              return _webLayout(context);
            } else {
              return _mobileLayout(context);
            }
          },
        ),
      ),
    );
  }

  // Mobile layout
  Widget _mobileLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _logo(),
          const SizedBox(height: 48),
          _buttons(context),
        ],
      ),
    );
  }

  // Web layout
  Widget _webLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 80),
      child: Row(
        children: [
          Expanded(child: Center(child: _logo(size: 300))),
          Container(
            width: 3,
            height: 350,
            color: Colors.grey.shade400,
            margin: const EdgeInsets.symmetric(horizontal: 40),
          ),
          Expanded(
            child: Center(
              child: SizedBox(width: 360, child: _buttons(context)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _logo({double size = 240}) {
    return Image.asset(
      'images/logo.gif',
      height: size,
      width: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.flutter_dash, size: 100, color: Colors.green);
      },
    );
  }

  Widget _buttons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthButton(
          text: 'Sign in with Google',
          color: const Color(0xFF61BF7C),
          textColor: Colors.white,
          icon: Icons.g_mobiledata,
          onPressed: () async {
            User? user = await signInWithGoogle(context);
            if (user != null && context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainProfileScreen()),
              );
            }
          },
        ),
        const SizedBox(height: 12),
        _AuthButton(
          text: 'Sign in with Facebook',
          color: const Color(0xFF1877F2),
          textColor: Colors.white,
          icon: Icons.facebook,
          onPressed: () async {
            User? user = await signInWithFacebook(context);
            if (user != null && context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainProfileScreen()),
              );
            }
          },
        ),
        const SizedBox(height: 12),
        _AuthButton(
          text: 'Sign in with Apple',
          color: Colors.black,
          textColor: Colors.white,
          icon: Icons.apple,
          onPressed: () async {
            User? user = await signInWithApple(context);
            if (user != null && context.mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainProfileScreen()),
              );
            }
          },
        ),
      ],
    );
  }

  // Google Sign-In
  Future<User?> signInWithGoogle(BuildContext context) async {
    try {
      if (kIsWeb) {
        GoogleAuthProvider provider = GoogleAuthProvider();
        provider.addScope('email');
        provider.addScope('profile');
        final userCredential =
        await FirebaseAuth.instance.signInWithPopup(provider);
        return userCredential.user;
      } else {
        final GoogleSignIn googleSignIn = GoogleSignIn(scopes: ['email']);
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
        if (googleUser == null) return null;

        final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        final UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

        return userCredential.user;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Google login failed: $e')));
      }
      return null;
    }
  }

  // Facebook Sign-In
  Future<User?> signInWithFacebook(BuildContext context) async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        final OAuthCredential credential =
        FacebookAuthProvider.credential(result.accessToken!.token);

        final UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

        return userCredential.user;
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Facebook login failed: ${result.message}')),
          );
        }
        return null;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Facebook login error: $e')));
      }
      return null;
    }
  }

  // Apple Sign-In
  Future<User?> signInWithApple(BuildContext context) async {
    try {
      if (!await SignInWithApple.isAvailable()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Apple Sign-In is not available on this device')),
          );
        }
        return null;
      }

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: credential.identityToken,
        accessToken: credential.authorizationCode,
      );

      final userCredential =
      await FirebaseAuth.instance.signInWithCredential(oauthCredential);

      return userCredential.user;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Apple login failed: $e')));
      }
      return null;
    }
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
        icon: Icon(icon, color: textColor, size: 28),
        label: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
