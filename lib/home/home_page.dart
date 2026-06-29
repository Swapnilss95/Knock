// ═══════════════════════════════════════════════════════════════
// lib/home/home_page.dart  —  Home / Dashboard
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, kGoldDark, GoldScaffold;
import '../requests/new_request_page.dart';
import '../services/database_service.dart';
import '../models/service_request_model.dart';
import '../models/service_model.dart';

class HomePage extends StatefulWidget {
  final String uid;
  final String name;

  const HomePage({super.key, required this.uid, required this.name});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, int> _stats = {};
  bool _statsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseService().getRequestCountByStatus(widget.uid);
    if (mounted) {
      setState(() {
        _stats = stats;
        _statsLoaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final greeting = _greeting();
    return GoldScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top bar ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting,
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.6),
                              fontSize: 13)),
                      Text(widget.name,
                          style: const TextStyle(
                              color: kGoldLight,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: kGold.withValues(alpha: 0.1),
                      border: Border.all(
                          color: kGold.withValues(alpha: 0.3)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('PREMIUM',
                        style: TextStyle(
                            color: kGoldLight,
                            fontSize: 10,
                            letterSpacing: 1.5)),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Dashboard stats (backend-driven) ──
              _StatsRow(stats: _stats, loaded: _statsLoaded),

              const SizedBox(height: 20),

              // ── Active request alert (backend-driven) ──
              _ActiveRequestBanner(uid: widget.uid),

              const SizedBox(height: 20),

              // ── Hero banner ──
              _HeroBanner(onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          NewRequestPage(uid: widget.uid)))),

              const SizedBox(height: 28),

              // ── Services header ──
              Text('Our Services',
                  style: TextStyle(
                      color: kGold.withValues(alpha: 0.55),
                      fontSize: 11,
                      letterSpacing: 1.5)),
              const SizedBox(height: 14),

              // ── Services grid (backend-driven) ──
              _ServicesGrid(uid: widget.uid),

              const SizedBox(height: 28),

              // ── Why us ──
              Text('Why Monochrome?',
                  style: TextStyle(
                      color: kGold.withValues(alpha: 0.55),
                      fontSize: 11,
                      letterSpacing: 1.5)),
              const SizedBox(height: 14),
              _WhyUsCard(),

              const SizedBox(height: 32),
              Center(
                child: Text('Knock Knock. Service is here.',
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.25),
                        fontSize: 12,
                        letterSpacing: 1.5)),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ── Stats Row (backend-driven) ────────────────────────────────
class _StatsRow extends StatelessWidget {
  final Map<String, int> stats;
  final bool loaded;

  const _StatsRow({required this.stats, required this.loaded});

  @override
  Widget build(BuildContext context) {
    if (!loaded) {
      return const SizedBox(
        height: 60,
        child: Center(
          child: SizedBox(
            width: 20, height: 20,
            child: CircularProgressIndicator(color: kGold, strokeWidth: 2),
          ),
        ),
      );
    }

    final items = [
      ('Pending',   stats['pending']   ?? 0, Icons.schedule,          Color(0xFF60A5FA)),
      ('Active',    (stats['confirmed'] ?? 0) + (stats['in_progress'] ?? 0),
                                                           Icons.build_circle,     kGold),
      ('Completed', stats['completed'] ?? 0, Icons.check_circle,      Color(0xFF4ADE80)),
      ('Total',     stats['total']    ?? 0, Icons.receipt_long,      kGoldLight),
    ];

    return Row(
      children: items.map((item) {
        final (label, count, icon, color) = item;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.06),
              border: Border.all(color: color.withValues(alpha: 0.2)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(height: 4),
                Text('$count',
                    style: const TextStyle(
                        color: kGoldLight,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Text(label,
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.5),
                        fontSize: 9,
                        letterSpacing: 0.5)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Active Request Banner (backend-driven) ────────────────────
class _ActiveRequestBanner extends StatelessWidget {
  final String uid;

  const _ActiveRequestBanner({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceRequest>>(
      stream: DatabaseService().getUserRequests(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        final requests = snapshot.data ?? [];
        final active = requests.where((r) => r.isActive).toList();

        if (active.isEmpty) return const SizedBox.shrink();

        final latest = active.first;
        final statusColor = switch (latest.status) {
          'confirmed'   => const Color(0xFF38BDF8),
          'in_progress' => kGold,
          _             => const Color(0xFF60A5FA),
        };

        // TODO: Navigate to request detail page when built
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.08),
            border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.engineering_outlined,
                  color: statusColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(latest.service,
                      style: const TextStyle(
                          color: kGoldLight,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                  Text(
                    latest.status.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8),
                  ),
                ],
              ),
            ),
          ]),
        );
      },
    );
  }
}

// ── Services Grid (backend-driven) ────────────────────────────
class _ServicesGrid extends StatelessWidget {
  final String uid;

  const _ServicesGrid({required this.uid});

  void _openRequest(BuildContext context, String serviceType) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              NewRequestPage(uid: uid, preselectedService: serviceType)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ServiceModel>>(
      stream: DatabaseService().getServices(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Failed to load services.',
                style: TextStyle(color: kGold.withValues(alpha: 0.5))),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(color: kGold, strokeWidth: 2),
            ),
          );
        }

        final services = snapshot.data ?? [];

        if (services.isEmpty) {
          return Center(
            child: Text('No services available yet.',
                style: TextStyle(color: kGold.withValues(alpha: 0.5))),
          );
        }

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.05,
          children: services.map((s) {
            return _ServiceCard(
              label: s.name,
              sub: s.description,
              color: s.color,
              icon: s.icon,
              onTap: () => _openRequest(context, s.name),
            );
          }).toList(),
        );
      },
    );
  }
}

// ── Hero Banner ────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _HeroBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              kGoldDark.withValues(alpha: 0.4),
              kGold.withValues(alpha: 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: kGold.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Book a Repair',
                    style: TextStyle(
                        color: kGoldLight,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Certified technicians at\nyour doorstep today.',
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.7),
                        fontSize: 13,
                        height: 1.4)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: kGold.withValues(alpha: 0.15),
                    border: Border.all(
                        color: kGold.withValues(alpha: 0.5)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text('Book Now →',
                      style: TextStyle(
                          color: kGoldLight,
                          fontSize: 13,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: kGold.withValues(alpha: 0.1),
              border: Border.all(color: kGold.withValues(alpha: 0.3)),
            ),
            child: const Icon(Icons.build_circle_outlined,
                color: kGold, size: 36),
          ),
        ]),
      ),
    );
  }
}

// ── Service Card ───────────────────────────────────────────────
class _ServiceCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const Spacer(),
            Text(label,
                style: const TextStyle(
                    color: kGoldLight,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(sub,
                style: TextStyle(
                    color: kGold.withValues(alpha: 0.5),
                    fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ── Why Us card ────────────────────────────────────────────────
class _WhyUsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final points = [
      (Icons.verified_outlined,     'Certified Technicians',
          'Background-checked & trained'),
      (Icons.schedule_outlined,     'Same-day Service',
          'Book before 12 PM, fixed today'),
      (Icons.workspace_premium_outlined, '90-day Warranty',
          'On all parts & labour'),
      (Icons.support_agent_outlined, '24/7 Support',
          'We\'re always reachable'),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.04),
        border: Border.all(color: kGold.withValues(alpha: 0.18)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: points.map((p) {
          final (icon, title, sub) = p;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: kGold, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: kGoldLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    Text(sub,
                        style: TextStyle(
                            color: kGold.withValues(alpha: 0.5),
                            fontSize: 11)),
                  ],
                ),
              ),
            ]),
          );
        }).toList(),
      ),
    );
  }
}