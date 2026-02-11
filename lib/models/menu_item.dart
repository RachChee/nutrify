// // lib/models/menu_item.dart
// // fake menu data, images are not compulsory

// class MenuItem {
//   final String name;
//   final String description;
//   final List<String> tags;

//   // Asset path OR local file path OR null
//   final String? imagePath;

//   const MenuItem({
//     required this.name,
//     required this.description,
//     required this.tags,
//     this.imagePath,
//   });
// }

// // Mock menu items (temporary, replace with real data later)
// const mockMenuItems = <MenuItem>[
//   MenuItem(
//     name: "Chicken Porridge",
//     description: "Warm, soft diet option",
//     tags: ["Halal", "Soft Diet"],
//     imagePath: "assets/images/chicken_porridge.jpg",
//   ),
//   MenuItem(
//     name: "Vegetarian Bee Hoon",
//     description: "Light meal with vegetables",
//     tags: ["Vegetarian"],
//     imagePath: "assets/images/vegetarian_beehoon.jpg",
//   ),
//   MenuItem(
//     name: "Fish Soup with Rice",
//     description: "Clear soup, balanced protein",
//     tags: ["No Pork", "Low Oil"],
//     imagePath: null,
//   ),
//   MenuItem(
//     name: "Oatmeal with Banana",
//     description: "High fibre breakfast option",
//     tags: ["Vegetarian", "High Fibre"],
//     imagePath: null,
//   ),
// ];

// lib/models/menu_item.dart

class MenuItem {
  final int? id; // food_id from database
  final String name;
  final String description;
  final List<String> tags;

  // Asset path OR URL from Supabase Storage
  final String? imagePath;

  const MenuItem({
    this.id,
    required this.name,
    required this.description,
    required this.tags,
    this.imagePath,
  });

  // NEW: Create from Supabase JSON
  factory MenuItem.fromSupabase(Map<String, dynamic> json) {
    // Tags are stored as jsonb array in Supabase
    List<String> tagsList = [];
    if (json['tags'] != null) {
      final tagsJson = json['tags'];
      if (tagsJson is List) {
        tagsList = tagsJson.map((e) => e.toString()).toList();
      }
    }

    return MenuItem(
      id: json['food_id'] as int?,
      name: json['food_name'] as String,
      description: json['description'] as String? ?? '',
      tags: tagsList,
      imagePath: json['reference_image'] as String?,
    );
  }

  // NEW: Convert to JSON for Supabase
  Map<String, dynamic> toSupabaseJson() {
    return {
      if (id != null) 'food_id': id,
      'food_name': name,
      'description': description,
      'tags': tags, // Supabase will handle jsonb conversion
      if (imagePath != null) 'reference_image': imagePath,
    };
  }

  // Create a copy with updated fields
  MenuItem copyWith({
    int? id,
    String? name,
    String? description,
    List<String>? tags,
    String? imagePath,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}

// Mock menu items (keeping as backup)
const mockMenuItems = <MenuItem>[
  MenuItem(
    name: "Chicken Porridge",
    description: "Warm, soft diet option",
    tags: ["Halal", "Soft Diet"],
    imagePath: "assets/images/chicken_porridge.jpg",
  ),
  MenuItem(
    name: "Vegetarian Bee Hoon",
    description: "Light meal with vegetables",
    tags: ["Vegetarian"],
    imagePath: "assets/images/vegetarian_beehoon.jpg",
  ),
  MenuItem(
    name: "Fish Soup with Rice",
    description: "Clear soup, balanced protein",
    tags: ["No Pork", "Low Oil"],
    imagePath: null,
  ),
  MenuItem(
    name: "Oatmeal with Banana",
    description: "High fibre breakfast option",
    tags: ["Vegetarian", "High Fibre"],
    imagePath: null,
  ),
];