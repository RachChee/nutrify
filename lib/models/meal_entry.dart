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

// Removed MealPhase

class MealEntry {
  final String patientId;
  final DateTime day; // date-only
  final MealType mealType;
  final DateTime createdAt;

  final String notes;
  final int? percentEaten;
  final String? selectedMeal; // <-- added for dropdown

  const MealEntry({
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.createdAt,
    required this.notes,
    required this.percentEaten,
    this.selectedMeal, // <-- added
  });

  MealEntry copyWith({
    String? notes,
    int? percentEaten,
    String? selectedMeal, // <-- added
  }) {
    return MealEntry(
      patientId: patientId,
      day: day,
      mealType: mealType,
      createdAt: createdAt,
      notes: notes ?? this.notes,
      percentEaten: percentEaten ?? this.percentEaten,
      selectedMeal: selectedMeal ?? this.selectedMeal, // <-- added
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
