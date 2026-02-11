import '../models/menu_item.dart';
import '../supabase/supabase_config.dart';

class MenuRepository {
  // Fetch all menu items from Supabase
  static Future<List<MenuItem>> fetchMenuItems() async {
    try {
      final response = await supabase
          .from('food_menu')
          .select()
          .order('food_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => MenuItem.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching menu items: $e');
      // Return mock data as fallback
      return mockMenuItems;
    }
  }

  // Search menu items by name or tags
  static Future<List<MenuItem>> searchMenuItems(String query) async {
    if (query.trim().isEmpty) {
      return fetchMenuItems();
    }

    try {
      final response = await supabase
          .from('food_menu')
          .select()
          .or('food_name.ilike.%$query%,description.ilike.%$query%')
          .order('food_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => MenuItem.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching menu items: $e');
      // Fallback to local search in mock data
      final q = query.toLowerCase();
      return mockMenuItems.where((item) {
        return item.name.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q) ||
            item.tags.any((tag) => tag.toLowerCase().contains(q));
      }).toList();
    }
  }

  // Get menu items available for a specific meal type (breakfast/lunch/dinner)
  static Future<List<MenuItem>> getMenuItemsForMealType(String mealType) async {
    try {
      // Query food_menu joined with meal_types
      final response = await supabase
          .from('food_menu')
          .select('*, meal_types!inner(meal_type)')
          .eq('meal_types.meal_type', mealType)
          .order('food_id');

      final List<dynamic> data = response as List<dynamic>;
      
      return data
          .map((json) => MenuItem.fromSupabase(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting menu items for meal type: $e');
      // Return all menu items as fallback
      return fetchMenuItems();
    }
  }

  // Add a new menu item
  static Future<MenuItem?> addMenuItem({
    required String name,
    required String description,
    required List<String> tags,
    String? imagePath,
    List<String> mealTypes = const [], // e.g., ['breakfast', 'lunch']
  }) async {
    try {
      // Insert into food_menu
      final response = await supabase
          .from('food_menu')
          .insert({
            'food_name': name,
            'description': description,
            'tags': tags,
            if (imagePath != null) 'reference_image': imagePath,
          })
          .select()
          .single();

      final menuItem = MenuItem.fromSupabase(response as Map<String, dynamic>);

      // Insert meal types if provided
      if (mealTypes.isNotEmpty && menuItem.id != null) {
        final mealTypeRecords = mealTypes.map((type) => {
          'food_id': menuItem.id,
          'meal_type': type,
        }).toList();

        await supabase.from('meal_types').insert(mealTypeRecords);
      }

      return menuItem;
    } catch (e) {
      print('Error adding menu item: $e');
      return null;
    }
  }

  // Update an existing menu item
  static Future<MenuItem?> updateMenuItem({
    required int foodId,
    required String name,
    required String description,
    required List<String> tags,
    String? imagePath,
  }) async {
    try {
      final response = await supabase
          .from('food_menu')
          .update({
            'food_name': name,
            'description': description,
            'tags': tags,
            if (imagePath != null) 'reference_image': imagePath,
          })
          .eq('food_id', foodId)
          .select()
          .single();

      return MenuItem.fromSupabase(response as Map<String, dynamic>);
    } catch (e) {
      print('Error updating menu item: $e');
      return null;
    }
  }

  // Delete a menu item
  static Future<bool> deleteMenuItem(int foodId) async {
    try {
      await supabase
          .from('food_menu')
          .delete()
          .eq('food_id', foodId);

      return true;
    } catch (e) {
      print('Error deleting menu item: $e');
      return false;
    }
  }
}