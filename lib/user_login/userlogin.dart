// ═══════════════════════════════════════════════════════════════
// lib/user_login/login_page.dart  —  Login UI
// ═══════════════════════════════════════════════════════════════
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:knock/user_login/signup.dart';
import 'package:lottie/lottie.dart';

import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, kGoldDark;
import '../widgets/gold_field.dart' show GoldField;
import '../widgets/gold_button.dart' show GoldButton;
import 'auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with TickerProviderStateMixin {
  late final AnimationController _fanCtrl;
  late final AnimationController _tvCtrl;
  late final AnimationController _acCtrl;

  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isLoading       = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _fanCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat();
    _tvCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
    _acCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _fanCtrl.dispose();
    _tvCtrl.dispose();
    _acCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _snack('Enter your email address above first.');
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      _snack('Password reset email sent! Check your inbox.',
          color: Colors.green);
    } catch (e) {
      if (!mounted) return;
      _snack('Could not send reset email: $e');
    }
  }

  Future<void> _handleLogin() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _snack('Please enter your email and password.');
      return;
    }
    if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _snack('Please enter a valid email address.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseAuthService()
          .signInWithEmailPassword(email, password);
      // AuthGate's stream auto-navigates to MainShell
      if (mounted) setState(() => _isLoading = false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final msg = switch (e.code) {
        'user-not-found'         => 'No account found for this email.',
        'wrong-password'         => 'Incorrect password. Try again.',
        'invalid-email'          => 'Email address is badly formatted.',
        'user-disabled'          => 'This account has been disabled.',
        'too-many-requests'      => 'Too many attempts. Try again later.',
        'network-request-failed' => 'No internet connection.',
        'invalid-credential'     =>
            'Email or password is incorrect.\nTap "Forgot password?" to reset.',
        _                        =>
            'Sign-in failed [${e.code}]: ${e.message}',
      };
      _snack(msg,
          color: Colors.redAccent,
          duration: const Duration(seconds: 5));
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _snack('Unexpected error: $e', color: Colors.redAccent);
    }
  }

  void _snack(String msg,
      {Color? color, Duration duration = const Duration(seconds: 3)}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: duration));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        // ── Animated GIF background ──
        Positioned.fill(
          child: Image.network(
            'https://media.giphy.com/media/xT9IgG50Lg7russbDa/giphy.gif',
            fit: BoxFit.cover,
            loadingBuilder: (_, child, progress) =>
                progress == null
                    ? child
                    : Container(
                        color: const Color(0xFF000510),
                        child: const Center(
                            child: CircularProgressIndicator(
                                color: kGold))),
            errorBuilder: (_, __, _) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF000510),
                    Color(0xFF0A0030),
                    Color(0xFF000510),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),

        // ── Dark overlay ──
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xCC000510),
                  Color(0x991A0050),
                  Color(0xCC050020),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),

        // ── Shimmer strip ──
        Positioned(
          top: 0, left: 0, right: 0, height: 3,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Color(0xFF00BFFF),
                  Colors.white,
                  Color(0xFF00BFFF),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // ── Login card ──
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: Container(
                width: 340,
                padding:
                    const EdgeInsets.fromLTRB(28, 28, 28, 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  border: Border.all(
                      color: kGold.withValues(alpha: 0.25)),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: kGold.withValues(alpha: 0.12),
                          border: Border.all(
                              color: kGold.withValues(alpha: 0.35)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('PREMIUM SERVICE',
                            style: TextStyle(
                                color: kGoldLight,
                                fontSize: 10,
                                letterSpacing: 1.5)),
                      ),
                      const SizedBox(height: 12),

                      // Appliance animations
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          _AcUnit(ctrl: _acCtrl),
                          const SizedBox(width: 14),
                          _FanWidget(ctrl: _fanCtrl),
                          const SizedBox(width: 14),
                          _TvWidget(ctrl: _tvCtrl),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Lottie.network(
                        'https://assets3.lottiefiles.com/packages/lf20_5njp3vgg.json',
                        height: 70,
                        errorBuilder: (_, __, _) => const Icon(
                            Icons.electrical_services,
                            color: kGold,
                            size: 50),
                      ),

                      const Text('Monochrome Repair',
                          style: TextStyle(
                              color: kGoldLight,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 4),
                      Text('Knock Knock. Service is here.',
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.6),
                              fontSize: 13)),
                      const SizedBox(height: 20),

                      GoldField(
                        hint: 'Email Address',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      GoldField(
                        hint: 'Password',
                        controller: _passwordCtrl,
                        obscure: _obscurePassword,
                        suffix: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: kGold.withValues(alpha: 0.5),
                            size: 18,
                          ),
                          onPressed: () => setState(() =>
                              _obscurePassword =
                                  !_obscurePassword),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Login button
                      GoldButton(
                        label: 'LOG IN',
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ),
                      const SizedBox(height: 6),

                      TextButton(
                        onPressed: _handleForgotPassword,
                        child: Text('Forgot password?',
                            style: TextStyle(
                                color: kGold.withValues(alpha: 0.4),
                                fontSize: 12)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SignUpPage()),
                        ),
                        child: Text('New user? Create Account',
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


// ── Appliance mini-widgets ──────────────────────────────────────

class _FanWidget extends StatelessWidget {
  final AnimationController ctrl;
  const _FanWidget({required this.ctrl});

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kGold.withValues(alpha: 0.08),
            border: Border.all(color: kGold.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: ctrl,
              builder: (_, _) => Transform.rotate(
                angle: ctrl.value * 2 * pi,
                child: CustomPaint(
                    size: const Size(32, 32),
                    painter: _FanPainter()),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('FAN',
            style: TextStyle(
                color: kGold.withValues(alpha: 0.5),
                fontSize: 9,
                letterSpacing: 1)),
      ]);
}

class _FanPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final p = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * 2 * pi / 3);
      p.color = i == 0
          ? kGold
          : (i == 1 ? kGoldLight : kGoldDark);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, -3, 13, 6),
              const Radius.circular(4)),
          p);
      canvas.restore();
    }
    canvas.drawCircle(c, 4, Paint()..color = kGold);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _TvWidget extends StatelessWidget {
  final AnimationController ctrl;
  const _TvWidget({required this.ctrl});

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Transform.rotate(
              angle: -0.3,
              child: Container(width: 2, height: 14, color: kGoldDark)),
          const SizedBox(width: 6),
          Transform.rotate(
              angle: 0.3,
              child: Container(width: 2, height: 14, color: kGoldDark)),
        ]),
        Container(
          width: 46,
          height: 32,
          decoration: BoxDecoration(
              color: const Color(0xFF1A1200),
              border: Border.all(color: kGoldDark),
              borderRadius: BorderRadius.circular(4)),
          padding: const EdgeInsets.all(4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(children: [
              Container(color: const Color(0xFF0A2010)),
              AnimatedBuilder(
                animation: ctrl,
                builder: (_, __) => Positioned(
                  top: ctrl.value * 28 - 4,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                        color: Colors.greenAccent.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Container(width: 10, height: 4, color: kGoldDark),
        const SizedBox(height: 4),
        Text('TV',
            style: TextStyle(
                color: kGold.withValues(alpha: 0.5),
                fontSize: 9,
                letterSpacing: 1)),
      ]);
}

class _AcUnit extends StatelessWidget {
  final AnimationController ctrl;
  const _AcUnit({required this.ctrl});

  @override
  Widget build(BuildContext context) => Column(children: [
        Container(
          width: 46,
          height: 28,
          decoration: BoxDecoration(
              color: const Color(0xFF1C0A00),
              border: Border.all(color: kGoldDark),
              borderRadius: BorderRadius.circular(5)),
          padding:
              const EdgeInsets.symmetric(vertical: 4, horizontal: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              3,
              (i) => AnimatedBuilder(
                animation: ctrl,
                builder: (_, __) {
                  final opacity =
                      (sin((ctrl.value + i * 0.33) * 2 * pi) * 0.3 +
                              0.5)
                          .clamp(0.2, 0.85);
                  return Container(
                    height: 2,
                    decoration: BoxDecoration(
                        color: kGold.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(1)),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('AC',
            style: TextStyle(
                color: kGold.withValues(alpha: 0.5),
                fontSize: 9,
                letterSpacing: 1)),
      ]);
}