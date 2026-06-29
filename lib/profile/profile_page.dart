// ═══════════════════════════════════════════════════════════════
// lib/profile/profile_page.dart  —  Profile tab
// ═══════════════════════════════════════════════════════════════
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, kGoldDark, GoldScaffold;
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  final String uid;
  final String name;
  final String email;

  const ProfilePage({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _role    = 'customer';
  String _name    = '';
  bool   _loading = true;

  @override
  void initState() {
    super.initState();
    _name = widget.name;
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final user = await DatabaseService().getUserProfile(widget.uid);
      if (user != null && mounted) {
        setState(() {
          _role    = user.role;
          _name    = user.name;
          _loading = false;
        });
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _initials {
    final parts = _name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D0A1F),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: kGold.withValues(alpha: 0.3))),
        title: const Text('Sign Out',
            style: TextStyle(color: kGoldLight)),
        content: Text('Are you sure you want to sign out?',
            style: TextStyle(
                color: kGold.withValues(alpha: 0.7))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style:
                    TextStyle(color: kGold.withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseAuth.instance.signOut();
      // AuthGate stream auto-navigates to LoginPage
    }
  }

  @override
  Widget build(BuildContext context) {
    return GoldScaffold(
      body: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: kGold))
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ── Header ──
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('My Profile',
                              style: TextStyle(
                                  color: kGoldLight,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: kGold.withValues(alpha: 0.12),
                              border: Border.all(
                                  color: kGold.withValues(alpha: 0.4)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _role.toUpperCase(),
                              style: const TextStyle(
                                  color: kGoldLight,
                                  fontSize: 10,
                                  letterSpacing: 1.5),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // ── Avatar ──
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [kGoldDark, kGold],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: kGold.withValues(alpha: 0.35),
                                blurRadius: 24,
                                spreadRadius: 2),
                          ],
                        ),
                        child: Center(
                          child: Text(_initials,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(_name,
                          style: const TextStyle(
                              color: kGoldLight,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(widget.email,
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.6),
                              fontSize: 14)),

                      const SizedBox(height: 32),

                      // ── Info card ──
                      _GlassCard(
                        child: Column(children: [
                          _InfoRow(
                              icon: Icons.person_outline,
                              label: 'Full Name',
                              value: _name),
                          _Divider(),
                          _InfoRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: widget.email),
                          _Divider(),
                          _InfoRow(
                              icon: Icons.badge_outlined,
                              label: 'User ID',
                              value: widget.uid,
                              mono: true),
                          _Divider(),
                          _InfoRow(
                              icon: Icons.verified_user_outlined,
                              label: 'Role',
                              value: _role),
                        ]),
                      ),

                      const SizedBox(height: 20),

                      // ── Actions card ──
                      _GlassCard(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 4, bottom: 12),
                              child: Text('Account',
                                  style: TextStyle(
                                      color:
                                          kGold.withValues(alpha: 0.5),
                                      fontSize: 11,
                                      letterSpacing: 1.5)),
                            ),
                            _ActionRow(
                              icon: Icons.edit_outlined,
                              label: 'Edit Profile',
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditProfilePage(
                                      uid:   widget.uid,
                                      name:  _name,
                                      email: widget.email,
                                    ),
                                  ),
                                );
                                // Refresh after edit
                                _loadProfile();
                              },
                            ),
                            _Divider(),
                            _ActionRow(
                              icon: Icons.logout,
                              label: 'Sign Out',
                              danger: true,
                              onTap: _signOut,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                      Text('Monochrome Repair',
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.25),
                              fontSize: 12,
                              letterSpacing: 2)),
                    ],
                  ),
                ),
        ),
    );
  }
}

// ── Shared sub-widgets ─────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            border: Border.all(color: kGold.withValues(alpha: 0.22)),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: kGold.withValues(alpha: 0.05),
                  blurRadius: 24,
                  spreadRadius: 2),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool mono;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kGold, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.5),
                        fontSize: 11,
                        letterSpacing: 0.8)),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        color: kGoldLight,
                        fontSize: mono ? 11 : 14,
                        fontFamily: mono ? 'monospace' : null),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? Colors.redAccent : kGoldLight;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: TextStyle(color: color, fontSize: 14))),
          Icon(Icons.chevron_right,
              color: danger
                  ? Colors.redAccent.withValues(alpha: 0.5)
                  : kGold.withValues(alpha: 0.4),
              size: 18),
        ]),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Divider(
      color: kGold.withValues(alpha: 0.1), height: 1, thickness: 1);
}