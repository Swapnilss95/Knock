
// ═══════════════════════════════════════════════════════════════
// lib/requests/requests_page.dart  —  My Service Requests
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../models/service_request_model.dart';
import '../services/database_service.dart';
import '../widgets/gold_scaffold.dart' show kGold, kGoldLight, GoldScaffold;
import 'new_request_page.dart';

class RequestsPage extends StatelessWidget {
  final String uid;
  const RequestsPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return GoldScaffold(
      body: SafeArea(
          child: Column(children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Requests',
                      style: TextStyle(
                          color: kGoldLight,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => NewRequestPage(uid: uid))),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: kGold.withValues(alpha: 0.12),
                        border: Border.all(
                            color: kGold.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, color: kGoldLight, size: 14),
                          SizedBox(width: 4),
                          Text('New',
                              style: TextStyle(
                                  color: kGoldLight,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Requests list (realtime) ──
            Expanded(
              child: StreamBuilder<List<ServiceRequest>>(
                stream: DatabaseService().getUserRequests(uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: kGold));
                  }

                  final requests = snapshot.data ?? [];

                  if (requests.isEmpty) {
                    return _EmptyState(
                        onBook: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    NewRequestPage(uid: uid))));
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 4),
                    itemCount: requests.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      return _RequestCard(
                          request: requests[i], uid: uid);
                    },
                  );
                },
              ),
            ),
          ]),
        ),
    );
  }
}

// ── Request Card ───────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final ServiceRequest request;
  final String uid;

  const _RequestCard({required this.request, required this.uid});

  @override
  Widget build(BuildContext context) {
    final service = request.service;
    final status  = request.status;
    final address = request.address;
    final notes   = request.notes ?? '';
    final date    =
        '${request.createdAt.day}/${request.createdAt.month}/${request.createdAt.year}';

    final (statusColor, statusIcon) = switch (status.toLowerCase()) {
      'completed'   => (const Color(0xFF4ADE80), Icons.check_circle),
      'confirmed'   => (const Color(0xFF38BDF8), Icons.verified),
      'in_progress' => (kGold,                   Icons.build_circle),
      'cancelled'   => (Colors.redAccent,         Icons.cancel),
      _             => (const Color(0xFF60A5FA),  Icons.schedule),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kGold.withValues(alpha: 0.04),
        border: Border.all(color: kGold.withValues(alpha: 0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(service,
                  style: const TextStyle(
                      color: kGoldLight,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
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
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(statusIcon, color: statusColor, size: 11),
                const SizedBox(width: 4),
                Text(status.replaceAll('_', ' ').toUpperCase(),
                    style: TextStyle(
                        color: statusColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8)),
              ]),
            ),
          ]),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.location_on_outlined,
                  color: kGold.withValues(alpha: 0.5), size: 13),
              const SizedBox(width: 4),
              Expanded(
                child: Text(address,
                    style: TextStyle(
                        color: kGold.withValues(alpha: 0.6),
                        fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ),
            ]),
          ],
          if (request.technicianName != null) ...[
            const SizedBox(height: 4),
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
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(notes,
                style: TextStyle(
                    color: kGold.withValues(alpha: 0.45),
                    fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 8),
          Divider(
              color: kGold.withValues(alpha: 0.1),
              height: 1,
              thickness: 1),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.calendar_today_outlined,
                color: kGold.withValues(alpha: 0.4), size: 11),
            const SizedBox(width: 4),
            Expanded(
              child: Text('Booked on $date',
                  style: TextStyle(
                      color: kGold.withValues(alpha: 0.4),
                      fontSize: 11)),
            ),
            // Cancel button for pending requests
            if (request.isPending)
              GestureDetector(
                onTap: () => _cancelRequest(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withValues(alpha: 0.08),
                    border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Cancel',
                      style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ),
          ]),
        ],
      ),
    );
  }

  void _cancelRequest(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D0A1F),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: kGold.withValues(alpha: 0.3))),
        title: const Text('Cancel Request',
            style: TextStyle(color: kGoldLight)),
        content: Text('Are you sure you want to cancel this request?',
            style: TextStyle(color: kGold.withValues(alpha: 0.7))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('No',
                style: TextStyle(color: kGold.withValues(alpha: 0.6))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await DatabaseService().cancelRequest(request.id, uid);
    }
  }
}

// ── Empty state ────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onBook;
  const _EmptyState({required this.onBook});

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
                border: Border.all(color: kGold.withValues(alpha: 0.2)),
              ),
              child: Icon(Icons.build_outlined,
                  color: kGold.withValues(alpha: 0.5), size: 36),
            ),
            const SizedBox(height: 20),
            const Text('No requests yet',
                style: TextStyle(
                    color: kGoldLight,
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Book your first repair and we\'ll\nbe at your door today.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: kGold.withValues(alpha: 0.5),
                  fontSize: 13,
                  height: 1.5),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onBook,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.12),
                  border: Border.all(color: kGold.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Book a Repair',
                    style: TextStyle(
                        color: kGoldLight,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}