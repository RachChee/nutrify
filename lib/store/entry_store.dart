import '../models/meal_entry.dart';

class EntryStore {
  EntryStore._();
  static final EntryStore instance = EntryStore._();

  final Map<String, MealEntry> _byKey = {};

  String _key(String patientId, DateTime day, MealType meal, MealPhase phase) {
    final dd = dateOnly(day);
    return '$patientId-${dd.year}-${dd.month}-${dd.day}-${meal.name}-${phase.name}';
  }

  MealEntry? get(String patientId, DateTime day, MealType meal, MealPhase phase) {
    return _byKey[_key(patientId, day, meal, phase)];
  }

  void upsert(MealEntry entry) {
    _byKey[_key(entry.patientId, entry.day, entry.mealType, entry.phase)] = entry;
  }

  void remove(String patientId, DateTime day, MealType meal, MealPhase phase) {
    _byKey.remove(_key(patientId, day, meal, phase));
  }

  void clear() => _byKey.clear();
}

enum MealProgress { none, beforeOnly, complete }

MealProgress mealProgressFor({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) {
  final before = EntryStore.instance.get(patientId, day, meal, MealPhase.before);
  final after = EntryStore.instance.get(patientId, day, meal, MealPhase.after);

  if (before == null && after == null) return MealProgress.none;
  if (before != null && after == null) return MealProgress.beforeOnly;
  return MealProgress.complete;
}
