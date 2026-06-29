// ═══════════════════════════════════════════════════════════════
// lib/requests/order_history_page.dart  —  Order History Timeline
// ═══════════════════════════════════════════════════════════════
import 'dart:ui';
import 'package:flutter/material.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, GoldScaffold;
import '../models/service_request_model.dart';

import '../services/database_service.dart';

class OrderHistoryPage extends StatelessWidget {
  final String uid;
  const OrderHistoryPage({super.key, required this.uid});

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
                const Text('Order History',
                    style: TextStyle(
                        color: kGoldLight,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ]),
            ),

            // ── Order list ──
            Expanded(
              child: StreamBuilder<List<ServiceRequest>>(
                stream: DatabaseService().getOrderHistory(uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: kGold));
                  }

                  final orders = snapshot.data ?? [];

                  if (orders.isEmpty) {
                    return _EmptyHistory();
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 14),
                    itemBuilder: (_, i) =>
                        _OrderCard(request: orders[i]),
                  );
                },
              ),
            ),
          ]),
        ),
    );
  }
}

// ── Order Card ─────────────────────────────────────────────────
class _OrderCard extends StatelessWidget {
  final ServiceRequest request;
  const _OrderCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final isCompleted = request.isCompleted;
    final statusColor =
        isCompleted ? const Color(0xFF4ADE80) : Colors.redAccent;
    final statusIcon =
        isCompleted ? Icons.check_circle : Icons.cancel;
    final statusLabel =
        isCompleted ? 'COMPLETED' : 'CANCELLED';

    final date =
        '${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            border: Border.all(
                color: statusColor.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ──
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_serviceIcon(request.service),
                      color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.service,
                          style: const TextStyle(
                              color: kGoldLight,
                              fontSize: 15,
                              fontWeight: FontWeight.bold)),
                      Text('Booked on $date',
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.5),
                              fontSize: 11)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    border: Border.all(
                        color: statusColor.withValues(alpha: 0.4)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon,
                          color: statusColor, size: 11),
                      const SizedBox(width: 4),
                      Text(statusLabel,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8)),
                    ],
                  ),
                ),
              ]),

              // ── Details ──
              if (request.address.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(children: [
                  Icon(Icons.location_on_outlined,
                      color: kGold.withValues(alpha: 0.5), size: 13),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(request.address,
                        style: TextStyle(
                            color: kGold.withValues(alpha: 0.6),
                            fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ],

              if (request.technicianName != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.person_outline,
                      color: kGold.withValues(alpha: 0.5), size: 13),
                  const SizedBox(width: 4),
                  Text('Technician: ${request.technicianName}',
                      style: TextStyle(
                          color: kGold.withValues(alpha: 0.6),
                          fontSize: 12)),
                ]),
              ],

              if (request.finalCost != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.currency_rupee,
                      color: kGold.withValues(alpha: 0.5), size: 13),
                  const SizedBox(width: 4),
                  Text('₹${request.finalCost!.toStringAsFixed(0)}',
                      style: TextStyle(
                          color: kGold.withValues(alpha: 0.6),
                          fontSize: 12)),
                ]),
              ],

              // ── Status Timeline ──
              if (request.statusHistory.isNotEmpty) ...[
                const SizedBox(height: 14),
                Divider(
                    color: kGold.withValues(alpha: 0.1),
                    height: 1,
                    thickness: 1),
                const SizedBox(height: 12),
                Text('STATUS HISTORY',
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.4),
                        fontSize: 9,
                        letterSpacing: 1.5)),
                const SizedBox(height: 8),
                ...request.statusHistory.map((entry) {
                  final entryColor = _statusColor(entry.status);
                  final time =
                      '${entry.changedAt.day}/${entry.changedAt.month} at '
                      '${entry.changedAt.hour.toString().padLeft(2, '0')}:'
                      '${entry.changedAt.minute.toString().padLeft(2, '0')}';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: entryColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.note ?? entry.status.replaceAll('_', ' '),
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.6),
                              fontSize: 11),
                        ),
                      ),
                      Text(time,
                          style: TextStyle(
                              color: kGold.withValues(alpha: 0.35),
                              fontSize: 10)),
                    ]),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _serviceIcon(String service) {
    return switch (service.toLowerCase()) {
      String s when s.contains('ac')              => Icons.ac_unit,
      String s when s.contains('tv')              => Icons.tv,
      String s when s.contains('fan')             => Icons.toys,
      String s when s.contains('refrigerator')    => Icons.kitchen,
      String s when s.contains('washing')         => Icons.local_laundry_service,
      String s when s.contains('microwave')       => Icons.microwave,
      _                                           => Icons.build,
    };
  }

  Color _statusColor(String status) {
    return switch (status) {
      'completed'   => const Color(0xFF4ADE80),
      'in_progress' => kGold,
      'confirmed'   => const Color(0xFF60A5FA),
      'cancelled'   => Colors.redAccent,
      _             => const Color(0xFF60A5FA),
    };
  }
}

// ── Empty History ──────────────────────────────────────────────
class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kGold.withValues(alpha: 0.08),
                border:
                    Border.all(color: kGold.withValues(alpha: 0.2)),
              ),
              child: Icon(Icons.history,
                  color: kGold.withValues(alpha: 0.5), size: 36),
            ),
            const SizedBox(height: 20),
            const Text('No history yet',
                style: TextStyle(
                    color: kGoldLight,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Completed and cancelled\norders will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: kGold.withValues(alpha: 0.5),
                  fontSize: 13,
                  height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
