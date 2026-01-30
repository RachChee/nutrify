// lib/models/menu_item.dart

class MenuItem {
  final String name;
  final String description;
  final List<String> tags;

  // For now we use a placeholder icon instead of real images.
  // Later you can add: final String imageUrl; or final String assetPath;
  const MenuItem({
    required this.name,
    required this.description,
    required this.tags,
  });
}

// Mock menu items (temporary, replace with real data later)
const mockMenuItems = <MenuItem>[
  MenuItem(
    name: "Chicken Porridge",
    description: "Warm, soft diet option",
    tags: ["Halal", "Soft Diet"],
  ),
  MenuItem(
    name: "Vegetarian Bee Hoon",
    description: "Light meal with vegetables",
    tags: ["Vegetarian"],
  ),
  MenuItem(
    name: "Fish Soup with Rice",
    description: "Clear soup, balanced protein",
    tags: ["No Pork", "Low Oil"],
  ),
  MenuItem(
    name: "Oatmeal with Banana",
    description: "High fibre breakfast option",
    tags: ["Vegetarian", "High Fibre"],
  ),
];
