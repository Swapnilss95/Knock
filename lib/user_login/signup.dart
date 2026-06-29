// ═══════════════════════════════════════════════════════════════
// lib/user_login/signup_page.dart  —  Sign Up UI
// ═══════════════════════════════════════════════════════════════
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, GoldScaffold;
import '../widgets/gold_field.dart' show GoldField;
import '../widgets/gold_button.dart' show GoldButton;
import 'auth_service.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();

  bool _isLoading       = false;
  bool _obscurePass     = true;
  bool _obscureConfirm  = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final name     = _nameCtrl.text.trim();
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final confirm  = _confirmCtrl.text.trim();

    if (name.isEmpty || email.isEmpty ||
        password.isEmpty || confirm.isEmpty) {
      _snack('Please fill in all fields.');
      return;
    }
    if (password != confirm) {
      _snack('Passwords do not match.');
      return;
    }
    if (password.length < 6) {
      _snack('Password must be at least 6 characters.');
      return;
    }
    if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(email)) {
      _snack('Please enter a valid email address.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await FirebaseAuthService()
          .signUpWithEmailPassword(email, password);

      if (user != null) {
        // Update display name
        await user.updateDisplayName(name);

        // Save to Firestore via DatabaseService
        await DatabaseService().createUserProfile(UserModel(
          uid:       user.uid,
          name:      name,
          email:     email,
          role:      'customer',
          createdAt: DateTime.now(),
        ));
      }

      // AuthGate stream auto-navigates on success
      if (mounted) setState(() => _isLoading = false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final msg = switch (e.code) {
        'email-already-in-use' =>
            'An account already exists for this email.',
        'invalid-email'        => 'Email address is badly formatted.',
        'weak-password'        => 'Password is too weak.',
        _                      =>
            'Sign-up failed [${e.code}]: ${e.message}',
      };
      _snack(msg, color: Colors.redAccent);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack('Unexpected error: $e', color: Colors.redAccent);
    }
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return GoldScaffold(
      body: Stack(children: [
        // ── Back button ──
        Positioned(
          top: 48,
          left: 16,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: kGold),
            onPressed: () => Navigator.pop(context),
          ),
        ),

        // ── Sign up card ──
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: 28, vertical: 80),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    border: Border.all(
                        color: kGold.withValues(alpha: 0.25)),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kGold.withValues(alpha: 0.1),
                          border: Border.all(
                              color: kGold.withValues(alpha: 0.3)),
                        ),
                        child: const Icon(
                            Icons.person_add_outlined,
                            color: kGold,
                            size: 28),
                      ),
                      const SizedBox(height: 16),
                      const Text('Create Account',
                          style: TextStyle(
                              color: kGoldLight,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      Text('Join Monochrome Repair',
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.55),
                              fontSize: 13)),
                      const SizedBox(height: 24),

                      // Fields
                      GoldField(
                        hint: 'Full Name',
                        controller: _nameCtrl,
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 12),
                      GoldField(
                        hint: 'Email Address',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        icon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 12),
                      GoldField(
                        hint: 'Password',
                        controller: _passwordCtrl,
                        obscure: _obscurePass,
                        icon: Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscurePass
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: kGold.withValues(alpha: 0.5),
                            size: 18,
                          ),
                          onPressed: () => setState(
                              () => _obscurePass = !_obscurePass),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GoldField(
                        hint: 'Confirm Password',
                        controller: _confirmCtrl,
                        obscure: _obscureConfirm,
                        icon: Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: kGold.withValues(alpha: 0.5),
                            size: 18,
                          ),
                          onPressed: () => setState(() =>
                              _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Sign up button
                      GoldButton(
                        label: 'CREATE ACCOUNT',
                        isLoading: _isLoading,
                        onPressed: _handleSignUp,
                      ),
                      const SizedBox(height: 16),

                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Already have an account? Log In',
                            style: TextStyle(
                                color: kGold.withValues(alpha: 0.5),
                                fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

}
