import '../models/meal_entry.dart';
import '../services/meal_entry_repository.dart';

class EntryStore {
  EntryStore._();
  static final EntryStore instance = EntryStore._();

  // DEPRECATED: Old in-memory storage (keeping for backward compatibility during migration)
  final Map<String, MealEntry> _byKey = {};

  String _key(String patientId, DateTime day, MealType meal) {
    final dd = dateOnly(day);
    return '$patientId-${dd.year}-${dd.month}-${dd.day}-${meal.name}';
  }

  // NEW: Get from Supabase
  Future<MealEntry?> getAsync(String patientId, DateTime day, MealType meal) async {
    return await MealEntryRepository.getMealEntry(
      patientId: patientId,
      day: day,
      mealType: meal,
    );
  }

  // OLD: Get from memory (for backward compatibility)
  MealEntry? get(String patientId, DateTime day, MealType meal) {
    return _byKey[_key(patientId, day, meal)];
  }

  // NEW: Upsert to Supabase
  Future<void> upsertAsync(MealEntry entry) async {
    // Also store in memory for backward compatibility
    _byKey[_key(entry.patientId, entry.day, entry.mealType)] = entry;
    
    // Save to Supabase
    await MealEntryRepository.upsertMealEntry(entry);
  }

  // OLD: Upsert to memory only (keeping for now)
  void upsert(MealEntry entry) {
    _byKey[_key(entry.patientId, entry.day, entry.mealType)] = entry;
    // Also save to Supabase in background
    upsertAsync(entry);
  }

  // NEW: Remove from Supabase
  Future<void> removeAsync(String patientId, DateTime day, MealType meal) async {
    _byKey.remove(_key(patientId, day, meal));
    
    await MealEntryRepository.deleteMealEntry(
      patientId: patientId,
      day: day,
      mealType: meal,
    );
  }

  // OLD: Remove from memory only
  void remove(String patientId, DateTime day, MealType meal) {
    _byKey.remove(_key(patientId, day, meal));
    // Also remove from Supabase in background
    removeAsync(patientId, day, meal);
  }

  // NEW: Clear all from Supabase
  Future<void> clearAsync() async {
    _byKey.clear();
    await MealEntryRepository.clearAllEntries();
  }

  // OLD: Clear memory only
  void clear() {
    _byKey.clear();
    // Also clear Supabase in background
    clearAsync();
  }
}

// UPDATED: Async version
enum MealProgress { none, complete }

Future<MealProgress> mealProgressFor({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) async {
  final entry = await EntryStore.instance.getAsync(patientId, day, meal);
  return entry == null ? MealProgress.none : MealProgress.complete;
}

// OLD: Sync version (deprecated but kept for compatibility)
MealProgress mealProgressForSync({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) {
  final entry = EntryStore.instance.get(patientId, day, meal);
  return entry == null ? MealProgress.none : MealProgress.complete;
}