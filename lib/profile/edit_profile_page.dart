// ═══════════════════════════════════════════════════════════════
// lib/profile/edit_profile_page.dart  —  Edit Profile
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, GoldScaffold;
import '../widgets/gold_field.dart' show GoldField;
import '../widgets/gold_button.dart' show GoldButton;

class EditProfilePage extends StatefulWidget {
  final String uid;
  final String name;
  final String email;

  const EditProfilePage({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameCtrl;
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl     = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _isLoading    = false;
  bool _obscureCurr  = true;
  bool _obscureNew   = true;
  bool _obscureConf  = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final newName = _nameCtrl.text.trim();
    if (newName.isEmpty) {
      _snack('Name cannot be empty.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Update via DatabaseService
      await DatabaseService().updateUserProfile(widget.uid, {'name': newName});

      // Update Firebase Auth display name
      await FirebaseAuth.instance.currentUser
          ?.updateDisplayName(newName);

      if (!mounted) return;
      _snack('Profile updated!', color: Colors.green);
    } catch (e) {
      if (!mounted) return;
      _snack('Failed to update: $e', color: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changePassword() async {
    final curr = _currentPassCtrl.text.trim();
    final nw   = _newPassCtrl.text.trim();
    final conf = _confirmPassCtrl.text.trim();

    if (curr.isEmpty || nw.isEmpty || conf.isEmpty) {
      _snack('Fill in all password fields.');
      return;
    }
    if (nw != conf) {
      _snack('New passwords do not match.');
      return;
    }
    if (nw.length < 6) {
      _snack('New password must be at least 6 characters.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final cred = EmailAuthProvider.credential(
          email: widget.email, password: curr);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(nw);

      if (!mounted) return;
      _snack('Password changed!', color: Colors.green);
      _currentPassCtrl.clear();
      _newPassCtrl.clear();
      _confirmPassCtrl.clear();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'wrong-password' => 'Current password is incorrect.',
        'weak-password'  => 'New password is too weak.',
        _                => 'Error [${e.code}]: ${e.message}',
      };
      _snack(msg, color: Colors.redAccent);
    } catch (e) {
      if (!mounted) return;
      _snack('Unexpected error: $e', color: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      body: SafeArea(
        child: Column(children: [
          // ── App bar ──
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios,
                    color: kGold, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              const Text('Edit Profile',
                  style: TextStyle(
                      color: kGoldLight,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ]),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Avatar ──
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF92400E), kGold],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                              color: kGold.withValues(alpha: 0.3),
                              blurRadius: 20),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _nameCtrl.text.isNotEmpty
                              ? _nameCtrl.text[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(widget.email,
                        style: TextStyle(
                            color: kGold.withValues(alpha: 0.5),
                            fontSize: 12)),
                  ),

                  const SizedBox(height: 28),

                  // ── Name section ──
                  _sectionLabel('Personal Info'),
                  const SizedBox(height: 12),
                  GoldField(
                    hint: 'Full Name',
                    controller: _nameCtrl,
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  GoldButton(
                    label: 'SAVE CHANGES',
                    isLoading: _isLoading,
                    onPressed: _saveProfile,
                  ),

                  const SizedBox(height: 32),
                  Divider(
                      color: kGold.withValues(alpha: 0.12),
                      thickness: 1),
                  const SizedBox(height: 24),

                  // ── Password section ──
                  _sectionLabel('Change Password'),
                  const SizedBox(height: 12),
                  GoldField(
                    hint: 'Current Password',
                    controller: _currentPassCtrl,
                    obscure: _obscureCurr,
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureCurr
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: kGold.withValues(alpha: 0.5),
                        size: 18,
                      ),
                      onPressed: () => setState(
                          () => _obscureCurr = !_obscureCurr),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GoldField(
                    hint: 'New Password',
                    controller: _newPassCtrl,
                    obscure: _obscureNew,
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureNew
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: kGold.withValues(alpha: 0.5),
                        size: 18,
                      ),
                      onPressed: () =>
                          setState(() => _obscureNew = !_obscureNew),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GoldField(
                    hint: 'Confirm New Password',
                    controller: _confirmPassCtrl,
                    obscure: _obscureConf,
                    icon: Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _obscureConf
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: kGold.withValues(alpha: 0.5),
                        size: 18,
                      ),
                      onPressed: () => setState(
                          () => _obscureConf = !_obscureConf),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.08),
                        border: Border.all(
                            color:
                                Colors.redAccent.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextButton(
                        onPressed:
                            _isLoading ? null : _changePassword,
                        child: const Text('CHANGE PASSWORD',
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }

  Widget _sectionLabel(String label) => Text(label,
      style: TextStyle(
          color: kGold.withValues(alpha: 0.55),
          fontSize: 11,
          letterSpacing: 1.2));
}