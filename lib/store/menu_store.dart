// // lib/store/menu_store.dart
// // to centralise menu data across pages
// // this menu store is initialised using the mock data and keeps all newly added menu items in a single list during the app's runtime
// // this ensures that when a new menu item gets added, all pages will automatically reflect the updated data.

// import '../models/menu_item.dart';

// class MenuStore {
//   MenuStore._();
//   static final MenuStore instance = MenuStore._();

//   // Start with mock data, but keep it mutable in the store.
//   final List<MenuItem> _items = List<MenuItem>.from(mockMenuItems);

//   // Read-only view for UI pages
//   List<MenuItem> get items => List.unmodifiable(_items);

//   // Dropdown list for meal titles (for when adding a new log entry)
//   List<String> get mealNames => _items.map((e) => e.name).toList();

//   // Add a new menu item
//   void add(MenuItem item) {
//     _items.add(item);
//   }
// }
// lib/store/menu_store.dart

import '../models/menu_item.dart';
import '../services/menu_repository.dart';

class MenuStore {
  MenuStore._();
  static final MenuStore instance = MenuStore._();

  // In-memory cache (for backward compatibility)
  List<MenuItem> _items = List<MenuItem>.from(mockMenuItems);
  bool _isLoaded = false;

  // Read-only view for UI pages
  List<MenuItem> get items => List.unmodifiable(_items);

  // Dropdown list for meal titles (for when adding a new log entry)
  List<String> get mealNames => _items.map((e) => e.name).toList();

  // NEW: Load from Supabase
  Future<void> loadFromSupabase() async {
    final menuItems = await MenuRepository.fetchMenuItems();
    _items = menuItems;
    _isLoaded = true;
  }

  // NEW: Get menu items for specific meal type
  Future<List<MenuItem>> getItemsForMealType(String mealType) async {
    return await MenuRepository.getMenuItemsForMealType(mealType);
  }

  // NEW: Add a menu item to Supabase
  Future<bool> addAsync(MenuItem item, {List<String> mealTypes = const []}) async {
    final added = await MenuRepository.addMenuItem(
      name: item.name,
      description: item.description,
      tags: item.tags,
      imagePath: item.imagePath,
      mealTypes: mealTypes,
    );

    if (added != null) {
      _items.add(added);
      return true;
    }
    return false;
  }

  // OLD: Add to memory only (keeping for backward compatibility)
  void add(MenuItem item) {
    _items.add(item);
    // Also save to Supabase in background
    addAsync(item);
  }

  // NEW: Refresh from Supabase
  Future<void> refresh() async {
    await loadFromSupabase();
  }
}