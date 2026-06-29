// ═══════════════════════════════════════════════════════════════
// lib/models/service_model.dart  —  Service data model (Firestore-backed)
// ═══════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  final String id;
  final String name;
  final String description;
  final String iconName;   // Material Icons name as string, e.g. 'ac_unit'
  final int iconColor;      // Color value as int, e.g. 0xFF00BFFF
  final bool isActive;
  final int sortOrder;
  final DateTime createdAt;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.iconName,
    required this.iconColor,
    this.isActive = true,
    this.sortOrder = 0,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name':        name,
      'description': description,
      'iconName':    iconName,
      'iconColor':   iconColor,
      'isActive':    isActive,
      'sortOrder':   sortOrder,
      'createdAt':   FieldValue.serverTimestamp(),
    };
  }

  factory ServiceModel.fromMap(String id, Map<String, dynamic> data) {
    return ServiceModel(
      id:          id,
      name:        data['name']        as String? ?? '',
      description: data['description'] as String? ?? '',
      iconName:    data['iconName']     as String? ?? 'build',
      iconColor:   data['iconColor']    as int? ?? 0xFFF59E0B,
      isActive:    data['isActive']     as bool? ?? true,
      sortOrder:   data['sortOrder']    as int? ?? 0,
      createdAt:   _toDateTime(data['createdAt']),
    );
  }

  factory ServiceModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return ServiceModel.fromMap(doc.id, data);
  }

  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  IconData get icon {
    switch (iconName) {
      case 'ac_unit':               return Icons.ac_unit;
      case 'tv':                    return Icons.tv;
      case 'toys':                  return Icons.toys;
      case 'kitchen':               return Icons.kitchen;
      case 'local_laundry_service': return Icons.local_laundry_service;
      case 'microwave':             return Icons.microwave;
      default:                      return Icons.build;
    }
  }

  Color get color => Color(iconColor);

  @override
  String toString() => 'ServiceModel(id: $id, name: $name)';
}
