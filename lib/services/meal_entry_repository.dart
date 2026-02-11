import '../models/meal_entry.dart';
import '../supabase/supabase_config.dart';

class MealEntryRepository {
  // Get a specific meal entry
  static Future<MealEntry?> getMealEntry({
    required String patientId,
    required DateTime day,
    required MealType mealType,
  }) async {
    try {
      final dateStr = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      
      final response = await supabase
          .from('meal_entry')
          .select()
          .eq('patient_id', int.parse(patientId))
          .eq('meal_date', dateStr)
          .eq('meal_type', mealType.dbValue)
          .maybeSingle();

      if (response == null) return null;

      return MealEntry.fromSupabase(response as Map<String, dynamic>);
    } catch (e) {
      print('Error getting meal entry: $e');
      return null;
    }
  }

  // Save or update a meal entry
  static Future<MealEntry?> upsertMealEntry(MealEntry entry) async {
    try {
      final json = entry.toSupabaseJson();

      // Check if entry already exists
      final existing = await getMealEntry(
        patientId: entry.patientId,
        day: entry.day,
        mealType: entry.mealType,
      );

      if (existing != null) {
        // Update existing entry
        json['meal_entry_id'] = existing.id;
        final response = await supabase
            .from('meal_entry')
            .update(json)
            .eq('meal_entry_id', existing.id!)
            .select()
            .single();

        return MealEntry.fromSupabase(response as Map<String, dynamic>);
      } else {
        // Insert new entry
        json.remove('meal_entry_id'); // Don't include ID for new entries
        final response = await supabase
            .from('meal_entry')
            .insert(json)
            .select()
            .single();

        return MealEntry.fromSupabase(response as Map<String, dynamic>);
      }
    } catch (e) {
      print('Error upserting meal entry: $e');
      return null;
    }
  }

  // Delete a meal entry
  static Future<bool> deleteMealEntry({
    required String patientId,
    required DateTime day,
    required MealType mealType,
  }) async {
    try {
      final existing = await getMealEntry(
        patientId: patientId,
        day: day,
        mealType: mealType,
      );

      if (existing == null || existing.id == null) return false;

      await supabase
          .from('meal_entry')
          .delete()
          .eq('meal_entry_id', existing.id!);

      return true;
    } catch (e) {
      print('Error deleting meal entry: $e');
      return false;
    }
  }

  // Get all meal entries for a patient on a specific day
  static Future<List<MealEntry>> getMealEntriesForDay({
    required String patientId,
    required DateTime day,
  }) async {
    try {
      final dateStr = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      
      final response = await supabase
          .from('meal_entry')
          .select()
          .eq('patient_id', int.parse(patientId))
          .eq('meal_date', dateStr);

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => MealEntry.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting meal entries for day: $e');
      return [];
    }
  }

  // Clear all meal entries (for testing)
  static Future<bool> clearAllEntries() async {
    try {
      await supabase.from('meal_entry').delete().neq('meal_entry_id', 0);
      return true;
    } catch (e) {
      print('Error clearing entries: $e');
      return false;
    }
  }
}

// Helper function to get meal progress (for UI)
enum MealProgress { none, complete }

Future<MealProgress> mealProgressFor({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) async {
  final entry = await MealEntryRepository.getMealEntry(
    patientId: patientId,
    day: day,
    mealType: meal,
  );
  return entry == null ? MealProgress.none : MealProgress.complete;
}