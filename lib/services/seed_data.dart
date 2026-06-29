// ═══════════════════════════════════════════════════════════════
// lib/services/seed_data.dart  —  Seeds initial Firestore data
// ═══════════════════════════════════════════════════════════════
//
// Call seedInitialData() once after Firebase.initializeApp() to
// populate services and timeSlots collections.
// Call seedDemoDataForUser(uid) after login to populate demo
// technicians and sample service requests for testing.
// ═══════════════════════════════════════════════════════════════
import 'database_service.dart';

/// Seeds reference data (services + time slots). Runs at app startup
/// before authentication — safe because firestore.rules allows
/// unauthenticated create for these collections.
Future<void> seedInitialData() async {
  await DatabaseService().seedAllData();
}

/// Seeds demo technicians and sample service requests for the given
/// user. Designed to be called once after login so that the Firestore
/// write rules (which require request.auth) are satisfied.
Future<void> seedDemoDataForUser(String uid) async {
  final db = DatabaseService();
  await db.seedDemoTechnicians();
  await db.seedDemoRequests(uid);
}
