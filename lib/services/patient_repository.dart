import '../models/patient.dart';
import '../supabase/supabase_config.dart';

class PatientRepository {
  // Fetch patients from Supabase, return as old Patient model
  static Future<List<Patient>> fetchPatients() async {
    try {
      final response = await supabase
          .from('patients')
          .select()
          .order('patient_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching patients: $e');
      // Return mock data as fallback
      return mockPatients;
    }
  }

  // Search patients by name or room
  static Future<List<Patient>> searchPatients(String query) async {
    if (query.trim().isEmpty) {
      return fetchPatients();
    }

    try {
      final response = await supabase
          .from('patients')
          .select()
          .or('name.ilike.%$query%,block.ilike.%$query%,room.ilike.%$query%,bed.ilike.%$query%')
          .order('patient_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => Patient.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching patients: $e');
      // Fallback to local search
      final q = query.toLowerCase();
      return mockPatients.where((p) {
        return p.name.toLowerCase().contains(q) ||
            p.room.toLowerCase().contains(q);
      }).toList();
    }
  }
}