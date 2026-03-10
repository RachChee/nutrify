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
  
  // NEW: Convert to string for database
  String get dbValue => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };
  
  // NEW: Create from database string
  static MealType fromString(String value) {
    return switch (value.toLowerCase()) {
      'breakfast' => MealType.breakfast,
      'lunch' => MealType.lunch,
      'dinner' => MealType.dinner,
      _ => throw ArgumentError('Invalid meal type: $value'),
    };
  }
}

class MealEntry {
  final String patientId;
  final DateTime day; // date-only
  final MealType mealType;
  final DateTime createdAt;

  final String notes;
  final int? percentEaten;
  final String? selectedMeal; // food name from dropdown

  // NEW: Fields for Supabase
  final int? id; // meal_entry_id from database
  final int? foodId; // reference to food_menu table
  final String? afterImageUrl; // image URL from storage

  const MealEntry({
    this.id,
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.createdAt,
    required this.notes,
    required this.percentEaten,
    this.selectedMeal,
    this.foodId,
    this.afterImageUrl,
  });

  MealEntry copyWith({
    int? id,
    String? notes,
    int? percentEaten,
    String? selectedMeal,
    int? foodId,
    String? afterImageUrl,
  }) {
    return MealEntry(
      id: id ?? this.id,
      patientId: patientId,
      day: day,
      mealType: mealType,
      createdAt: createdAt,
      notes: notes ?? this.notes,
      percentEaten: percentEaten ?? this.percentEaten,
      selectedMeal: selectedMeal ?? this.selectedMeal,
      foodId: foodId ?? this.foodId,
      afterImageUrl: afterImageUrl ?? this.afterImageUrl,
    );
  }

  // NEW: Create from Supabase JSON
  factory MealEntry.fromSupabase(Map<String, dynamic> json) {
    return MealEntry(
      id: json['meal_entry_id'] as int?,
      patientId: json['patient_id'].toString(),
      day: DateTime.parse(json['meal_date'] as String),
      mealType: MealTypeX.fromString(json['meal_type'] as String),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      notes: json['notes'] as String? ?? '',
      percentEaten: json['estimated_consumption_percentage'] as int?,
      selectedMeal: json['selected_meal'] as String?,
      foodId: json['food_id'] as int?,
      afterImageUrl: json['after_image_url'] as String?,
    );
  }

  // NEW: Convert to JSON for Supabase
  Map<String, dynamic> toSupabaseJson() {
    return {
      if (id != null) 'meal_entry_id': id,
      'patient_id': int.parse(patientId),
      'meal_date': '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
      'meal_type': mealType.dbValue,
      'notes': notes,
      if (percentEaten != null) 'estimated_consumption_percentage': percentEaten,
      if (foodId != null) 'food_id': foodId,
      if (afterImageUrl != null) 'after_image_url': afterImageUrl,
      // nurse_id will be added later when we have authentication
      'nurse_id': 1, // Temporary: default to nurse 1
    };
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