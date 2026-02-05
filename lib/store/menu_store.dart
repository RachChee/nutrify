// lib/store/menu_store.dart

import '../models/menu_item.dart';

class MenuStore {
  MenuStore._();
  static final MenuStore instance = MenuStore._();

  // Start with mock data, but keep it mutable in the store.
  final List<MenuItem> _items = List<MenuItem>.from(mockMenuItems);

  // Read-only view for UI pages
  List<MenuItem> get items => List.unmodifiable(_items);

  // Dropdown list for meal titles
  List<String> get mealNames => _items.map((e) => e.name).toList();

  // Add a new menu item
  void add(MenuItem item) {
    _items.add(item);
  }
}
