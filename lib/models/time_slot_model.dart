// ═══════════════════════════════════════════════════════════════
// lib/models/time_slot_model.dart  —  Time slot data model (Firestore-backed)
// ═══════════════════════════════════════════════════════════════
import 'package:cloud_firestore/cloud_firestore.dart';

class TimeSlotModel {
  final String id;
  final String label;       // e.g. '9:00 AM – 11:00 AM'
  final String timeStart;   // e.g. '09:00'
  final String timeEnd;     // e.g. '11:00'
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;

  const TimeSlotModel({
    required this.id,
    required this.label,
    required this.timeStart,
    required this.timeEnd,
    this.isActive = true,
    this.sortOrder = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'label':      label,
      'timeStart':  timeStart,
      'timeEnd':    timeEnd,
      'isActive':   isActive,
      'sortOrder':  sortOrder,
      'createdAt':  FieldValue.serverTimestamp(),
    };
  }

  factory TimeSlotModel.fromMap(String id, Map<String, dynamic> data) {
    return TimeSlotModel(
      id:        id,
      label:     data['label']     as String? ?? '',
      timeStart: data['timeStart'] as String? ?? '',
      timeEnd:   data['timeEnd']   as String? ?? '',
      isActive:  data['isActive']  as bool? ?? true,
      sortOrder: data['sortOrder'] as int? ?? 0,
      createdAt: _toDateTime(data['createdAt']),
    );
  }

  factory TimeSlotModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return TimeSlotModel.fromMap(doc.id, data);
  }

  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  @override
  String toString() => 'TimeSlotModel(id: $id, label: $label)';
}
