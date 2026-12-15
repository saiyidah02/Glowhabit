import 'package:flutter/material.dart';

import 'signup_screen.dart';

/// Compatibility entry point for callers that open the login flow directly.
/// The sign-up and login forms share the same UI and Firebase auth handling.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return SignupScreen(
      initialIsLogin: true,
      onAuthenticated: onLogin,
    );
  }
}
