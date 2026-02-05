// lib/models/menu_item.dart
class MenuItem {
  final String name;
  final String description;
  final List<String> tags;

  // Asset path OR local file path OR null
  final String? imagePath;

  const MenuItem({
    required this.name,
    required this.description,
    required this.tags,
    this.imagePath, // ✅ add optional param
  });
}

// Mock menu items (temporary, replace with real data later)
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
