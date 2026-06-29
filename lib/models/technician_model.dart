// ═══════════════════════════════════════════════════════════════
// lib/models/technician_model.dart  —  Technician data model
// ═══════════════════════════════════════════════════════════════
import 'package:cloud_firestore/cloud_firestore.dart';

class TechnicianModel {
  final String uid;
  final String name;
  final String phone;
  final List<String> specializations; // e.g. ['AC Repair', 'Fan Repair']
  final double rating;
  final int completedJobs;
  final bool isAvailable;
  final DateTime createdAt;

  const TechnicianModel({
    required this.uid,
    required this.name,
    required this.phone,
    this.specializations = const [],
    this.rating = 5.0,
    this.completedJobs = 0,
    this.isAvailable = true,
    required this.createdAt,
  });

  // ── Firestore serialization ──────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'uid':             uid,
      'name':            name,
      'phone':           phone,
      'specializations': specializations,
      'rating':          rating,
      'completedJobs':   completedJobs,
      'isAvailable':     isAvailable,
      'createdAt':       FieldValue.serverTimestamp(),
    };
  }

  factory TechnicianModel.fromMap(String uid, Map<String, dynamic> data) {
    return TechnicianModel(
      uid:             uid,
      name:            data['name']  as String? ?? '',
      phone:           data['phone'] as String? ?? '',
      specializations: List<String>.from(data['specializations'] ?? []),
      rating:          (data['rating'] as num?)?.toDouble() ?? 5.0,
      completedJobs:   data['completedJobs'] as int? ?? 0,
      isAvailable:     data['isAvailable'] as bool? ?? true,
      createdAt:       data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory TechnicianModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return TechnicianModel.fromMap(doc.id, data);
  }

  @override
  String toString() =>
      'TechnicianModel(uid: $uid, name: $name, available: $isAvailable)';
}
