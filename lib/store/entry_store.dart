import '../models/meal_entry.dart';

class EntryStore {
  EntryStore._();
  static final EntryStore instance = EntryStore._();

  final Map<String, MealEntry> _byKey = {};

  String _key(String patientId, DateTime day, MealType meal) {
    final dd = dateOnly(day);
    return '$patientId-${dd.year}-${dd.month}-${dd.day}-${meal.name}';
  }

  MealEntry? get(String patientId, DateTime day, MealType meal) {
    return _byKey[_key(patientId, day, meal)];
  }

  void upsert(MealEntry entry) {
    _byKey[_key(entry.patientId, entry.day, entry.mealType)] = entry;
  }

  void remove(String patientId, DateTime day, MealType meal) {
    _byKey.remove(_key(patientId, day, meal));
  }

  void clear() => _byKey.clear();
}

enum MealProgress { none, complete }

MealProgress mealProgressFor({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) {
  final entry = EntryStore.instance.get(patientId, day, meal);
  return entry == null ? MealProgress.none : MealProgress.complete;
}
