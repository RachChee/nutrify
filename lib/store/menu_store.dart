// lib/store/menu_store.dart
// to centralise menu data across pages
// this menu store is initialised using the mock data and keeps all newly added menu items in a single list during the app's runtime
// this ensures that when a new menu item gets added, all pages will automatically reflect the updated data.

import '../models/menu_item.dart';

class MenuStore {
  MenuStore._();
  static final MenuStore instance = MenuStore._();

  // Start with mock data, but keep it mutable in the store.
  final List<MenuItem> _items = List<MenuItem>.from(mockMenuItems);

  // Read-only view for UI pages
  List<MenuItem> get items => List.unmodifiable(_items);

  // Dropdown list for meal titles (for when adding a new log entry)
  List<String> get mealNames => _items.map((e) => e.name).toList();

  // Add a new menu item
  void add(MenuItem item) {
    _items.add(item);
  }
}
