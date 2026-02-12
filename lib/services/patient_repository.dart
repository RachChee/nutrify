import '../models/patient.dart';
import '../supabase/supabase_config.dart';

class PatientRepository {
  static const String _mealEntriesTable = 'meal_entry';
  static const String _mealEntryPk = 'meal_entry_id';

  static Future<List<Patient>> fetchPatients() async {
    try {
      final response =
      await supabase.from('patients').select().order('patient_id');

      final List<dynamic> data = response as List<dynamic>;

      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching patients: $e');
      return mockPatients; // fallback
    }
  }

  static Future<List<Patient>> searchPatients(String query) async {
    if (query.trim().isEmpty) {
      return fetchPatients();
    }

    try {
      final response = await supabase
          .from('patients')
          .select()
          .or(
          'name.ilike.%$query%,block.ilike.%$query%,room.ilike.%$query%,bed.ilike.%$query%')
          .order('patient_id');

      final List<dynamic> data = response as List<dynamic>;

      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching patients: $e');
      return mockPatients;
    }
  }
  // clears all meal entry
  static Future<void> clearAllMealEntries() async {
    try {
      await supabase.from(_mealEntriesTable).delete().gt(_mealEntryPk, 0);
    } catch (e) {
      print('Error clearing all meal entries: $e');
      rethrow;
    }
  }
}
