// ═══════════════════════════════════════════════════════════════
// lib/services/database_service.dart  —  Centralized Firestore layer
// ═══════════════════════════════════════════════════════════════
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/service_request_model.dart';
import '../models/technician_model.dart';
import '../models/service_model.dart';
import '../models/time_slot_model.dart';

class DatabaseService {
  // Singleton
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collection references ────────────────────────────────────
  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> get _requestsRef =>
      _db.collection('requests');

  CollectionReference<Map<String, dynamic>> get _techniciansRef =>
      _db.collection('technicians');

  CollectionReference<Map<String, dynamic>> get _servicesRef =>
      _db.collection('services');

  CollectionReference<Map<String, dynamic>> get _timeSlotsRef =>
      _db.collection('timeSlots');

  // ═════════════════════════════════════════════════════════════
  //  USER OPERATIONS
  // ═════════════════════════════════════════════════════════════

  /// Create a new user profile document (called on signup).
  Future<void> createUserProfile(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toMap());
  }

  /// Get a user profile by UID (one-time read).
  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDocument(doc);
  }

  /// Stream a user profile for real-time updates.
  Stream<UserModel?> userProfileStream(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromDocument(doc);
    });
  }

  /// Partial update of user profile fields.
  Future<void> updateUserProfile(
      String uid, Map<String, dynamic> fields) async {
    fields['updatedAt'] = FieldValue.serverTimestamp();
    await _usersRef.doc(uid).update(fields);
  }

  // ═════════════════════════════════════════════════════════════
  //  SERVICE REQUEST OPERATIONS
  // ═════════════════════════════════════════════════════════════

  /// Create a new service request and return the document ID.
  Future<String> createRequest(ServiceRequest request) async {
    final data = request.toMap();
    // Initialize statusHistory with the first entry
    data['statusHistory'] = [
      StatusHistoryEntry(
        status: 'pending',
        note: 'Request created',
        changedBy: request.uid,
        changedAt: DateTime.now(),
      ).toMap(),
    ];
    final docRef = await _requestsRef.add(data);
    return docRef.id;
  }

  /// Real-time stream of all requests for a specific user.
  Stream<List<ServiceRequest>> getUserRequests(String uid) {
    return _requestsRef
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceRequest.fromDocument(doc))
            .toList());
  }

  /// Get a single request by document ID.
  Future<ServiceRequest?> getRequestById(String requestId) async {
    final doc = await _requestsRef.doc(requestId).get();
    if (!doc.exists) return null;
    return ServiceRequest.fromDocument(doc);
  }

  /// Update request status with audit trail.
  Future<void> updateRequestStatus(
    String requestId, {
    required String newStatus,
    required String changedByUid,
    String? note,
  }) async {
    final entry = StatusHistoryEntry(
      status: newStatus,
      note: note,
      changedBy: changedByUid,
      changedAt: DateTime.now(),
    );

    final updateData = <String, dynamic>{
      'status':    newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
      'statusHistory': FieldValue.arrayUnion([entry.toMap()]),
    };

    // Mark completion timestamp
    if (newStatus == 'completed') {
      updateData['completedAt'] = FieldValue.serverTimestamp();
    }

    await _requestsRef.doc(requestId).update(updateData);
  }

  /// Cancel a request (only if still pending).
  Future<bool> cancelRequest(String requestId, String uid) async {
    final doc = await _requestsRef.doc(requestId).get();
    if (!doc.exists) return false;

    final data = doc.data()!;
    if (data['status'] != 'pending') return false;
    if (data['uid'] != uid) return false;

    await updateRequestStatus(
      requestId,
      newStatus: 'cancelled',
      changedByUid: uid,
      note: 'Cancelled by customer',
    );
    return true;
  }

  /// All requests (admin/technician view), with optional filters.
  Stream<List<ServiceRequest>> getAllRequests({
    String? status,
    String? service,
  }) {
    Query<Map<String, dynamic>> query = _requestsRef;

    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }
    if (service != null) {
      query = query.where('service', isEqualTo: service);
    }

    return query
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceRequest.fromDocument(doc))
            .toList());
  }

  // ═════════════════════════════════════════════════════════════
  //  TECHNICIAN OPERATIONS
  // ═════════════════════════════════════════════════════════════

  /// Create a technician profile.
  Future<void> createTechnician(TechnicianModel technician) async {
    await _techniciansRef.doc(technician.uid).set(technician.toMap());
  }

  /// Get available technicians, optionally filtered by specialization.
  Future<List<TechnicianModel>> getAvailableTechnicians({
    String? specialization,
  }) async {
    Query<Map<String, dynamic>> query =
        _techniciansRef.where('isAvailable', isEqualTo: true);

    if (specialization != null) {
      query = query.where('specializations',
          arrayContains: specialization);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => TechnicianModel.fromDocument(doc))
        .toList();
  }

  /// Assign a technician to a service request.
  Future<void> assignTechnician(
    String requestId,
    String technicianId,
    String technicianName,
  ) async {
    await _requestsRef.doc(requestId).update({
      'technicianId':   technicianId,
      'technicianName': technicianName,
      'updatedAt':      FieldValue.serverTimestamp(),
    });

    await updateRequestStatus(
      requestId,
      newStatus: 'confirmed',
      changedByUid: technicianId,
      note: 'Technician $technicianName assigned',
    );
  }

  /// Get a technician profile by UID.
  Future<TechnicianModel?> getTechnicianProfile(String uid) async {
    final doc = await _techniciansRef.doc(uid).get();
    if (!doc.exists) return null;
    return TechnicianModel.fromDocument(doc);
  }

  /// Toggle technician availability.
  Future<void> updateTechnicianAvailability(
      String uid, bool available) async {
    await _techniciansRef.doc(uid).update({'isAvailable': available});
  }

  // ═════════════════════════════════════════════════════════════
  //  SERVICE OPERATIONS
  // ═════════════════════════════════════════════════════════════

  /// Stream all active services (ordered by sortOrder when index exists).
  Stream<List<ServiceModel>> getServices() {
    return _servicesRef
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final services = snapshot.docs
              .map((doc) => ServiceModel.fromDocument(doc))
              .toList();
          services.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          return services;
        });
  }

  /// Create a service in Firestore.
  Future<void> createService(ServiceModel service) async {
    await _servicesRef.add(service.toMap());
  }

  /// Seed initial services if collection is empty.
  Future<void> seedServices() async {
    final snapshot = await _servicesRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final services = [
      _serviceData('AC Repair',  'Cooling & servicing',            'ac_unit',               0xFFFF00BFFF, 0),
      _serviceData('TV Repair',  'All brands & sizes',             'tv',                    0xFFF59E0B,  1),
      _serviceData('Fan Repair', 'Ceiling & table fans',           'toys',                  0xFFFCD34D,  2),
      _serviceData('Refrigerator', 'Gas & compressor',             'kitchen',               0xFF4ADE80,  3),
      _serviceData('Washing Machine', 'Front & top load',          'local_laundry_service', 0xFFA78BFA,  4),
      _serviceData('Microwave',  'All types',                      'microwave',             0xFFFB923C,  5),
    ];

    for (final s in services) {
      await _servicesRef.add(s);
    }
  }

  Map<String, dynamic> _serviceData(
    String name, String desc, String icon, int color, int order) {
    return {
      'name':        name,
      'description': desc,
      'iconName':    icon,
      'iconColor':   color,
      'isActive':    true,
      'sortOrder':   order,
      'createdAt':   FieldValue.serverTimestamp(),
    };
  }

  // ═════════════════════════════════════════════════════════════
  //  TIME SLOT OPERATIONS
  // ═════════════════════════════════════════════════════════════

  /// Stream all active time slots (ordered by sortOrder when index exists).
  Stream<List<TimeSlotModel>> getTimeSlots() {
    return _timeSlotsRef
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final slots = snapshot.docs
              .map((doc) => TimeSlotModel.fromDocument(doc))
              .toList();
          slots.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
          return slots;
        });
  }

  /// Seed initial time slots if collection is empty.
  Future<void> seedTimeSlots() async {
    final snapshot = await _timeSlotsRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final slots = [
      {'label': '9:00 AM – 11:00 AM',  'timeStart': '09:00', 'timeEnd': '11:00', 'isActive': true, 'sortOrder': 0},
      {'label': '11:00 AM – 1:00 PM',  'timeStart': '11:00', 'timeEnd': '13:00', 'isActive': true, 'sortOrder': 1},
      {'label': '2:00 PM – 4:00 PM',   'timeStart': '14:00', 'timeEnd': '16:00', 'isActive': true, 'sortOrder': 2},
      {'label': '4:00 PM – 6:00 PM',   'timeStart': '16:00', 'timeEnd': '18:00', 'isActive': true, 'sortOrder': 3},
    ];

    for (final slot in slots) {
      slot['createdAt'] = FieldValue.serverTimestamp();
      await _timeSlotsRef.add(slot);
    }
  }

  /// Seed all initial data (services + time slots).
  Future<void> seedAllData() async {
    await seedServices();
    await seedTimeSlots();
  }

  // ═════════════════════════════════════════════════════════════
  //  DEMO / SEED DATA FOR TESTING
  // ═════════════════════════════════════════════════════════════

  /// Seed sample technician profiles if collection is empty.
  Future<void> seedDemoTechnicians() async {
    final snapshot = await _techniciansRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final technicians = [
      TechnicianModel(
        uid:             'tech-rajesh',
        name:            'Rajesh Kumar',
        phone:           '9876543210',
        specializations: ['AC Repair', 'Refrigerator'],
        rating:          4.8,
        completedJobs:   45,
        isAvailable:     true,
        createdAt:       DateTime.now(),
      ),
      TechnicianModel(
        uid:             'tech-priya',
        name:            'Priya Sharma',
        phone:           '9876543211',
        specializations: ['TV Repair', 'Microwave'],
        rating:          4.9,
        completedJobs:   62,
        isAvailable:     true,
        createdAt:       DateTime.now(),
      ),
      TechnicianModel(
        uid:             'tech-amit',
        name:            'Amit Singh',
        phone:           '9876543212',
        specializations: ['Washing Machine', 'Fan Repair'],
        rating:          4.7,
        completedJobs:   38,
        isAvailable:     true,
        createdAt:       DateTime.now(),
      ),
      TechnicianModel(
        uid:             'tech-deepa',
        name:            'Deepa Patel',
        phone:           '9876543213',
        specializations: ['AC Repair', 'Washing Machine'],
        rating:          4.9,
        completedJobs:   51,
        isAvailable:     false,
        createdAt:       DateTime.now(),
      ),
    ];

    for (final tech in technicians) {
      await _techniciansRef.doc(tech.uid).set(tech.toMap());
    }
  }

  /// Seed sample service requests for a specific user if collection is empty.
  Future<void> seedDemoRequests(String uid) async {
    final snapshot = await _requestsRef.where('uid', isEqualTo: uid).limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final now = DateTime.now();
    final requests = [
      _demoRequestData(
        uid:       uid,
        service:   'AC Repair',
        address:   '42 MG Road, Indiranagar',
        slot:      '9:00 AM – 11:00 AM',
        status:    'completed',
        techId:    'tech-rajesh',
        techName:  'Rajesh Kumar',
        estCost:   1499,
        finalCost: 1299,
        createdAt: now.subtract(const Duration(days: 14)),
        completedAt: now.subtract(const Duration(days: 13)),
      ),
      _demoRequestData(
        uid:       uid,
        service:   'Fan Repair',
        address:   '15 BTM Layout',
        slot:      '2:00 PM – 4:00 PM',
        status:    'cancelled',
        techId:    'tech-amit',
        techName:  'Amit Singh',
        estCost:   499,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      _demoRequestData(
        uid:       uid,
        service:   'TV Repair',
        address:   '78 Koramangala',
        slot:      '11:00 AM – 1:00 PM',
        status:    'in_progress',
        techId:    'tech-priya',
        techName:  'Priya Sharma',
        estCost:   899,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      _demoRequestData(
        uid:       uid,
        service:   'Refrigerator',
        address:   '56 JP Nagar',
        slot:      '4:00 PM – 6:00 PM',
        status:    'confirmed',
        techId:    'tech-rajesh',
        techName:  'Rajesh Kumar',
        estCost:   1999,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      _demoRequestData(
        uid:       uid,
        service:   'Microwave',
        address:   '23 Whitefield',
        slot:      '9:00 AM – 11:00 AM',
        status:    'pending',
        createdAt: now,
      ),
    ];

    for (final data in requests) {
      await _requestsRef.add(data);
    }
  }

  Map<String, dynamic> _demoRequestData({
    required String uid,
    required String service,
    required String address,
    required String slot,
    required String status,
    String? techId,
    String? techName,
    double? estCost,
    double? finalCost,
    required DateTime createdAt,
    DateTime? completedAt,
  }) {
    final statusHistory = [StatusHistoryEntry(
      status:    'pending',
      note:      'Request created',
      changedBy: uid,
      changedAt: createdAt,
    ).toMap()];

    if (status == 'cancelled') {
      statusHistory.add(StatusHistoryEntry(
        status:    'cancelled',
        note:      'Cancelled by customer',
        changedBy: uid,
        changedAt: createdAt.add(const Duration(hours: 2)),
      ).toMap());
    } else if (status == 'confirmed' || status == 'in_progress' || status == 'completed') {
      statusHistory.add(StatusHistoryEntry(
        status:    'confirmed',
        note:      'Technician $techName assigned',
        changedBy: techId ?? '',
        changedAt: createdAt.add(const Duration(hours: 1)),
      ).toMap());

      if (status == 'in_progress' || status == 'completed') {
        statusHistory.add(StatusHistoryEntry(
          status:    'in_progress',
          note:      'Technician arrived at location',
          changedBy: techId ?? '',
          changedAt: createdAt.add(const Duration(hours: 3)),
        ).toMap());

        if (status == 'completed') {
          statusHistory.add(StatusHistoryEntry(
            status:    'completed',
            note:      'Service completed successfully',
            changedBy: techId ?? '',
            changedAt: completedAt ?? createdAt.add(const Duration(hours: 5)),
          ).toMap());
        }
      }
    }

    return {
      'uid':            uid,
      'service':        service,
      'address':        address,
      'slot':           slot,
      'notes':          '',
      'status':         status,
      'technicianId':   techId,
      'technicianName': techName,
      'estimatedCost':  estCost,
      'finalCost':      finalCost,
      'createdAt':      Timestamp.fromDate(createdAt),
      'updatedAt':      Timestamp.fromDate(createdAt.add(const Duration(hours: 2))),
      'completedAt':    completedAt != null ? Timestamp.fromDate(completedAt) : null,
      'statusHistory':  statusHistory,
    };
  }

  // ═════════════════════════════════════════════════════════════
  //  ORDER HISTORY & ANALYTICS
  // ═════════════════════════════════════════════════════════════

  /// Stream completed + cancelled requests for order history.
  Stream<List<ServiceRequest>> getOrderHistory(String uid) {
    return _requestsRef
        .where('uid', isEqualTo: uid)
        .where('status', whereIn: ['completed', 'cancelled'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ServiceRequest.fromDocument(doc))
            .toList());
  }

  /// Get request counts grouped by status (for dashboard stats).
  Future<Map<String, int>> getRequestCountByStatus(String uid) async {
    final snapshot =
        await _requestsRef.where('uid', isEqualTo: uid).get();

    final counts = <String, int>{
      'pending':     0,
      'confirmed':   0,
      'in_progress': 0,
      'completed':   0,
      'cancelled':   0,
      'total':       0,
    };

    for (final doc in snapshot.docs) {
      final status = doc.data()['status'] as String? ?? 'pending';
      counts[status] = (counts[status] ?? 0) + 1;
      counts['total'] = counts['total']! + 1;
    }

    return counts;
  }
}
