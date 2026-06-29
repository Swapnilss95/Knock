// ═══════════════════════════════════════════════════════════════
// lib/widgets/gold_field.dart  —  Reusable styled text field
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'gold_scaffold.dart' show kGold, kGoldLight;

class GoldField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType keyboardType;
  final IconData? icon;
  final Widget? suffix;
  final int maxLines;

  const GoldField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.icon,
    this.suffix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLines: maxLines,
      autocorrect: !obscure,
      enableSuggestions: !obscure,
      style: const TextStyle(color: kGoldLight, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kGold.withValues(alpha: 0.35)),
        prefixIcon: icon != null ? Icon(icon, color: kGold, size: 18) : null,
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
        border: _border(kGold.withValues(alpha: 0.2)),
        enabledBorder: _border(kGold.withValues(alpha: 0.2)),
        focusedBorder: _border(kGold, width: 1.5),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.0}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
