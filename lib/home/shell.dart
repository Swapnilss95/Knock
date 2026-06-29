// ═══════════════════════════════════════════════════════════════
// lib/home/main_shell.dart  —  Bottom-nav shell (Home / Requests / Profile)
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, kBg;
import 'home_page.dart';
import '../requests/requests_page.dart';
import '../profile/profile_page.dart';
import '../services/seed_data.dart';

class MainShell extends StatefulWidget {
  final String uid;
  final String name;
  final String email;

  const MainShell({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(uid: widget.uid, name: widget.name),
      RequestsPage(uid: widget.uid),
      ProfilePage(
          uid: widget.uid,
          name: widget.name,
          email: widget.email),
    ];
    // Seed demo data for testing after login (non-blocking)
    seedDemoDataForUser(widget.uid).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0A0515),
          border: Border(
              top: BorderSide(
                  color: kGold.withValues(alpha: 0.18), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: kGoldLight,
          unselectedItemColor: kGold.withValues(alpha: 0.35),
          selectedLabelStyle: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.bold,
              letterSpacing: 0.5),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.build_outlined),
              activeIcon: Icon(Icons.build),
              label: 'Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}