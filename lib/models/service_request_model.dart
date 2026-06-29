// ═══════════════════════════════════════════════════════════════
// lib/models/service_request_model.dart  —  Request data model
// ═══════════════════════════════════════════════════════════════
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceRequest {
  final String id;              // Firestore document ID
  final String uid;             // Customer's Firebase Auth UID
  final String service;         // e.g. 'AC Repair'
  final String address;
  final String slot;            // e.g. '9:00 AM – 11:00 AM'
  final String? notes;
  final String status;          // pending | confirmed | in_progress | completed | cancelled
  final String? technicianId;   // Assigned technician UID
  final String? technicianName; // Denormalized for display
  final double? estimatedCost;
  final double? finalCost;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final List<StatusHistoryEntry> statusHistory;

  const ServiceRequest({
    required this.id,
    required this.uid,
    required this.service,
    required this.address,
    required this.slot,
    this.notes,
    this.status = 'pending',
    this.technicianId,
    this.technicianName,
    this.estimatedCost,
    this.finalCost,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
    this.statusHistory = const [],
  });

  // ── Firestore serialization ──────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'uid':            uid,
      'service':        service,
      'address':        address,
      'slot':           slot,
      'notes':          notes ?? '',
      'status':         status,
      'technicianId':   technicianId,
      'technicianName': technicianName,
      'estimatedCost':  estimatedCost,
      'finalCost':      finalCost,
      'createdAt':      FieldValue.serverTimestamp(),
      'updatedAt':      updatedAt != null ? FieldValue.serverTimestamp() : null,
      'completedAt':    completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'statusHistory':  statusHistory.map((e) => e.toMap()).toList(),
    };
  }

  factory ServiceRequest.fromMap(String id, Map<String, dynamic> data) {
    final historyRaw = data['statusHistory'] as List<dynamic>? ?? [];
    return ServiceRequest(
      id:             id,
      uid:            data['uid']     as String? ?? '',
      service:        data['service'] as String? ?? '',
      address:        data['address'] as String? ?? '',
      slot:           data['slot']    as String? ?? '',
      notes:          data['notes']   as String?,
      status:         data['status']  as String? ?? 'pending',
      technicianId:   data['technicianId']   as String?,
      technicianName: data['technicianName'] as String?,
      estimatedCost:  (data['estimatedCost'] as num?)?.toDouble(),
      finalCost:      (data['finalCost']     as num?)?.toDouble(),
      createdAt:      _toDateTime(data['createdAt']),
      updatedAt:      data['updatedAt'] != null
          ? _toDateTime(data['updatedAt'])
          : null,
      completedAt:    data['completedAt'] != null
          ? _toDateTime(data['completedAt'])
          : null,
      statusHistory:  historyRaw
          .map((e) => StatusHistoryEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }

  factory ServiceRequest.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return ServiceRequest.fromMap(doc.id, data);
  }

  // ── Helpers ──────────────────────────────────────────────────

  bool get isPending    => status == 'pending';
  bool get isConfirmed  => status == 'confirmed';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted  => status == 'completed';
  bool get isCancelled  => status == 'cancelled';
  bool get isActive     => !isCompleted && !isCancelled;

  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  @override
  String toString() =>
      'ServiceRequest(id: $id, service: $service, status: $status)';
}

// ── Status History Entry ───────────────────────────────────────

class StatusHistoryEntry {
  final String status;
  final String? note;
  final String changedBy;  // UID of who changed the status
  final DateTime changedAt;

  const StatusHistoryEntry({
    required this.status,
    this.note,
    required this.changedBy,
    required this.changedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'status':    status,
      'note':      note,
      'changedBy': changedBy,
      'changedAt': Timestamp.fromDate(changedAt),
    };
  }

  factory StatusHistoryEntry.fromMap(Map<String, dynamic> data) {
    return StatusHistoryEntry(
      status:    data['status']    as String? ?? '',
      note:      data['note']      as String?,
      changedBy: data['changedBy'] as String? ?? '',
      changedAt: data['changedAt'] is Timestamp
          ? (data['changedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  @override
  String toString() => 'StatusHistory($status at $changedAt)';
}
