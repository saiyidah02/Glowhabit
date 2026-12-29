import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/auth_service.dart';

// Original class/file name retained so existing imports still compile.
// First-time users and returning users share the same Google sign-in screen.
class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    this.onAuthenticated,
    this.initialIsLogin = false,
  });

  // Compatibility for any older navigation code. The new app's root
  // Auth Gate reacts to Firebase directly and does not need this callback.
  final VoidCallback? onAuthenticated;
  final bool initialIsLogin;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const _gold = Color(0xFFFFD700);
  static const _lavender = Color(0xFFD0C4E8);

  final AuthService _authService = AuthService();
  bool _isLoading = false;

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      await _authService.signInWithGoogle();
      if (!mounted) return;
      // No navigation is needed here for the new Auth Gate.
      widget.onAuthenticated?.call();
    } on GoogleSignInException catch (error) {
      if (!mounted) return;
      if (error.code != GoogleSignInExceptionCode.canceled) {
        debugPrint('Google Sign-In failed: $error');
        _showMessage('Unable to continue with Google. Please try again.');
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      if (error.code != 'popup-closed-by-user' &&
          error.code != 'cancelled-popup-request') {
        debugPrint('Firebase sign-in failed: ${error.code}');
        _showMessage(error.message ?? 'Unable to sign in. Please try again.');
      }
    } catch (error) {
      if (!mounted) return;
      debugPrint('Sign-in failed: $error');
      _showMessage('Unable to sign in. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF170D28),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF36205C),
              Color(0xFF23143E),
              Color(0xFF170D28),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(28, 36, 28, 30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _GlowEmblem(),
                            const SizedBox(height: 24),
                            const Text(
                              'GlowHabit',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _gold,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your skin, your glow.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _lavender,
                                fontSize: 15,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 38),
                            const Text(
                              'Start your\nglow journey.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                height: 1.13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Build your daily skincare routine, track your '
                              'products and understand your skin.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _lavender,
                                fontSize: 15,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 30),
                            const _FeatureStrip(),
                            const SizedBox(height: 34),
                            SizedBox(
                              height: 58,
                              child: ElevatedButton(
                                onPressed:
                                    _isLoading ? null : _handleGoogleSignIn,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF211532),
                                  disabledBackgroundColor:
                                      const Color(0xFFE9E2F1),
                                  disabledForegroundColor:
                                      const Color(0xFF625472),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: _isLoading
                                    ? const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: Color(0xFF6B4FA1),
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text('Connecting…'),
                                        ],
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'G',
                                            style: TextStyle(
                                              color: Color(0xFF4285F4),
                                              fontSize: 23,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Flexible(
                                            child: Text(
                                              'Continue with Google',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 17),
                            const Text(
                              'One account for your skincare journey.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _lavender,
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlowEmblem extends StatelessWidget {
  const _GlowEmblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 118,
        height: 118,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF70548F)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x336B4FA1),
              blurRadius: 34,
              spreadRadius: 9,
            ),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFF7252AA), Color(0xFF422B68)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            size: 48,
            color: Color(0xFFFFD700),
          ),
        ),
      ),
    );
  }
}

class _FeatureStrip extends StatelessWidget {
  const _FeatureStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF51376F)),
      ),
      child: const Row(
        children: [
          Expanded(
            child: _Feature(
              icon: Icons.check_circle_outline_rounded,
              label: 'Routine',
            ),
          ),
          Expanded(
            child: _Feature(
              icon: Icons.inventory_2_outlined,
              label: 'Shelf',
            ),
          ),
          Expanded(
            child: _Feature(
              icon: Icons.insights_rounded,
              label: 'Analysis',
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFFD700), size: 25),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFD0C4E8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
