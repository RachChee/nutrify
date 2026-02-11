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