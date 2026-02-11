import '../models/patient_supabase.dart';
import '../supabase/supabase_config.dart';

class PatientService {
  // Fetch all patients from Supabase
  static Future<List<PatientSupabase>> fetchPatients() async {
  try {
    print('Fetching patients from Supabase...');
    
    final response = await supabase
        .from('patients')
        .select()
        .order('patient_id');

    print('Response: $response');
    print('Response type: ${response.runtimeType}');

    final List<dynamic> data = response as List<dynamic>;
    print('Number of patients: ${data.length}');
    
    return data
        .map((json) => PatientSupabase.fromJson(json as Map<String, dynamic>))
        .toList();
  } catch (e, stackTrace) {
    print('Error fetching patients: $e');
    print('Stack trace: $stackTrace');
    return [];
  }
}
  // Search patients by name or room
  static Future<List<PatientSupabase>> searchPatients(String query) async {
    if (query.trim().isEmpty) {
      return fetchPatients();
    }

    try {
      final response = await supabase
          .from('patients')
          .select()
          .or('name.ilike.%$query%,block.ilike.%$query%,room.ilike.%$query%')
          .order('patient_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => PatientSupabase.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching patients: $e');
      return [];
    }
  }

  // Add a new patient
  static Future<PatientSupabase?> addPatient({
    required String name,
    required String block,
    required String floor,
    required String room,
    required String bed,
  }) async {
    try {
      final response = await supabase
          .from('patients')
          .insert({
            'name': name,
            'block': block,
            'floor': floor,
            'room': room,
            'bed': bed,
          })
          .select()
          .single();

      return PatientSupabase.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      print('Error adding patient: $e');
      return null;
    }
  }
}