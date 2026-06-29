// ═══════════════════════════════════════════════════════════════
// lib/main.dart  —  Entry point + AuthGate
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:knock/user_login/userlogin.dart';
import 'package:knock/home/shell.dart';
import 'widgets/gold_scaffold.dart';
import 'services/seed_data.dart';

// Theme constants are now in widgets/gold_scaffold.dart
// Import them from there instead of defining locally.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  try { await seedInitialData(); } catch (_) { /* non-blocking: data will load when available */ }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monochrome Repair',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: kBg),
      home: const AuthGate(),
    );
  }
}

// ── Auth Gate ───────────────────────────────────────────────────
// Listens to Firebase auth state and routes automatically.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashScreen();
        }
        final user = snapshot.data;
        if (user != null) {
          return MainShell(
            uid:   user.uid,
            name:  user.displayName ?? user.email!.split('@').first,
            email: user.email ?? '',
          );
        }
        return const LoginPage();
      },
    );
  }
}

// ── Splash ──────────────────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return GoldScaffold(
      showGoldStrip: true,
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Monochrome Repair',
              style: TextStyle(
                color: kGoldLight,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: kGold, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}