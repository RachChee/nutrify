DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get short => switch (this) {
        MealType.breakfast => 'B',
        MealType.lunch => 'L',
        MealType.dinner => 'D',
      };

  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };
}

enum MealPhase { before, after }

extension MealPhaseX on MealPhase {
  String get label => switch (this) {
        MealPhase.before => 'Before meal',
        MealPhase.after => 'After meal',
      };
}

class MealEntry {
  final String patientId;
  final DateTime day; // date-only
  final MealType mealType;
  final MealPhase phase;
  final DateTime createdAt;

  final String notes;
  final int? percentEaten;

  const MealEntry({
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.phase,
    required this.createdAt,
    required this.notes,
    required this.percentEaten,
  });

  MealEntry copyWith({
    String? notes,
    int? percentEaten,
  }) {
    return MealEntry(
      patientId: patientId,
      day: day,
      mealType: mealType,
      phase: phase,
      createdAt: createdAt,
      notes: notes ?? this.notes,
      percentEaten: percentEaten ?? this.percentEaten,
    );
  }
}

String extractLineValue(String notes, String prefix) {
  for (final raw in notes.split('\n')) {
    final line = raw.trim();
    if (line.startsWith(prefix)) {
      return line.substring(prefix.length).trim();
    }
  }
  return '';
}

const mealSuggestions = <String>[
  'Mee Siam',
  'Laksa',
  'Kaya Butter Toast',
  'Chicken Rice',
  'Nasi Lemak',
  'Char Kway Teow',
  'Roti Prata',
  'Porridge',
  'Sandwich',
];
