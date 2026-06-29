// ═══════════════════════════════════════════════════════════════
// lib/widgets/gold_scaffold.dart  —  Reusable page layout
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';

const kGold      = Color(0xFFF59E0B);
const kGoldLight = Color(0xFFFCD34D);
const kGoldDark  = Color(0xFF92400E);
const kBg        = Color(0xFF000510);

/// Wraps every page in the dark gradient background + gold shimmer strip.
class GoldScaffold extends StatelessWidget {
  final Widget body;
  final bool showGoldStrip;

  const GoldScaffold({super.key, required this.body, this.showGoldStrip = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        // ── Background gradient ──
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kBg, Color(0xFF0A0020), Color(0xFF050015)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),

        // ── Gold shimmer top strip ──
        if (showGoldStrip)
          Positioned(
            top: 0, left: 0, right: 0, height: 3,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent, kGold, kGoldLight, kGold,
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

        body,
      ]),
    );
  }
}
