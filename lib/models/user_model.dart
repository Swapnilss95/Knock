// ═══════════════════════════════════════════════════════════════
// lib/models/user_model.dart  —  User data model
// ═══════════════════════════════════════════════════════════════
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;           // 'customer' | 'technician' | 'admin'
  final String? phone;
  final String? address;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'customer',
    this.phone,
    this.address,
    this.profileImageUrl,
    required this.createdAt,
    this.updatedAt,
  });

  // ── Firestore serialization ──────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      'name':            name,
      'email':           email,
      'role':            role,
      'phone':           phone,
      'address':         address,
      'profileImageUrl': profileImageUrl,
      'createdAt':       FieldValue.serverTimestamp(),
      if (updatedAt != null)
        'updatedAt':     FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid:             uid,
      name:            data['name']  as String? ?? '',
      email:           data['email'] as String? ?? '',
      role:            data['role']  as String? ?? 'customer',
      phone:           data['phone'] as String?,
      address:         data['address'] as String?,
      profileImageUrl: data['profileImageUrl'] as String?,
      createdAt:       _toDateTime(data['createdAt']),
      updatedAt:       data['updatedAt'] != null
          ? _toDateTime(data['updatedAt'])
          : null,
    );
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return UserModel.fromMap(doc.id, data);
  }

  // ── Helpers ──────────────────────────────────────────────────

  UserModel copyWith({
    String? name,
    String? email,
    String? role,
    String? phone,
    String? address,
    String? profileImageUrl,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid:             uid,
      name:            name            ?? this.name,
      email:           email           ?? this.email,
      role:            role            ?? this.role,
      phone:           phone           ?? this.phone,
      address:         address         ?? this.address,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt:       createdAt,
      updatedAt:       updatedAt       ?? this.updatedAt,
    );
  }

  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  @override
  String toString() => 'UserModel(uid: $uid, name: $name, role: $role)';
}
