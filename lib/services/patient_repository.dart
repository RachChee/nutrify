import '../models/patient.dart';
import '../supabase/supabase_config.dart';

class PatientRepository {
  static const String _patientsTable = 'patients';
  static const String _mealEntriesTable = 'meal_entry';
  static const String _mealEntryPk = 'meal_entry_id';

  /// Fetch all patients (ordered by patient_id)
  static Future<List<Patient>> fetchPatients() async {
    try {
      final response = await supabase
          .from(_patientsTable)
          .select()
          .order('patient_id');

      final data = response as List<dynamic>;

      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // ✅ CHANGED: removed mockPatients fallback (avoids undefined name error)
      // You can show a SnackBar in UI if you want.
      // ignore: avoid_print
      print('Error fetching patients: $e');
      return <Patient>[];
    }
  }

  /// Search patients by name/block/floor/room (NOT bed)
  static Future<List<Patient>> searchPatients(String query) async {
    final q = query.trim();
    if (q.isEmpty) return fetchPatients();

    try {
      final response = await supabase
          .from(_patientsTable)
          .select()
          .or(
        // ✅ CHANGED: added floor search, removed bed search
        'name.ilike.%$q%,block.ilike.%$q%,floor.ilike.%$q%,room.ilike.%$q%',
      )
          .order('patient_id');

      final data = response as List<dynamic>;

      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching patients: $e');
      return <Patient>[];
    }
  }

  /// Clear ALL meal entries (used by delete button)
  static Future<void> clearAllMealEntries() async {
    try {
      // Deletes all rows where PK > 0 (assuming PK is positive int)
      await supabase.from(_mealEntriesTable).delete().gt(_mealEntryPk, 0);
    } catch (e) {
      // ignore: avoid_print
      print('Error clearing all meal entries: $e');
      rethrow;
    }
  }
}
