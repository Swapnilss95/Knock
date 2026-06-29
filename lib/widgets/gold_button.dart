// ═══════════════════════════════════════════════════════════════
// lib/widgets/gold_button.dart  —  Reusable gold gradient button
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'gold_scaffold.dart' show kGold, kGoldLight;

/// Full-width gold gradient button with loading state.
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const GoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [
            Color(0x4DF59E0B),
            Color(0x4DD97706),
          ]),
          border: Border.all(color: kGold.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextButton(
          onPressed: isLoading ? null : onPressed,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      color: kGoldLight, strokeWidth: 2))
              : Text(label,
                  style: const TextStyle(
                      color: kGoldLight,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2)),
        ),
      ),
    );
  }
}
