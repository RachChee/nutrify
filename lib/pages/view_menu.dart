// lib/pages/view_menu.dart
// screen which displays a list of menu items
// the actual UI page!!

import 'package:flutter/material.dart'; // flutter's core UI

import '../models/menu_item.dart'; // data (MenuItem + mockMenuItems)
import '../theme/app_colors.dart'; // the app design
import '../widgets/menu_item_card.dart'; // to reuse the item card
import '../widgets/patient_search_bar.dart'; // reuse rachel's search bar
import '../pages/add_menu_item.dart'; // NEW: add menu item page

class ViewMenuPage extends StatefulWidget {
  const ViewMenuPage({super.key});

  @override
  State<ViewMenuPage> createState() => _ViewMenuPageState();
}

class _ViewMenuPageState extends State<ViewMenuPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  // NEW: mutable list we can add into (starts with mock data)
  late List<MenuItem> _allItems;

  @override
  void initState() {
    super.initState();
    _allItems = List<MenuItem>.from(mockMenuItems); // copy mock data
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // UPDATED: filter from _allItems (not mockMenuItems)
  List<MenuItem> _filteredItems() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allItems;

    return _allItems.where((m) {
      final nameHit = m.name.toLowerCase().contains(q);
      final descHit = m.description.toLowerCase().contains(q);
      final tagHit = m.tags.any((t) => t.toLowerCase().contains(q));
      return nameHit || descHit || tagHit;
    }).toList();
  }

  // NEW: open AddMenuItemPage and receive the created item back
  Future<void> _openAddMenuItemPage() async {
    final newItem = await Navigator.push<MenuItem>(
      context,
      MaterialPageRoute(builder: (_) => const AddMenuItemPage()),
    );

    if (newItem != null) {
      setState(() {
        _allItems.insert(0, newItem); // add to top
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Added: ${newItem.name}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "Food Menu",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add menu item",
            onPressed: _openAddMenuItemPage, // UPDATED
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PatientSearchBar(
            controller: _searchCtrl,
            hintText: "Search menu (name / tags)",
            onChanged: (v) => setState(() => _query = v),
            onClear: () => setState(() {
              _searchCtrl.clear();
              _query = '';
            }),
          ),
          const SizedBox(height: 14),
          Text(
            "Menu Items (${items.length})",
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(
                child: Text(
                  "No menu items found.",
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            ...items.map(
                  (m) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MenuItemCard(
                  item: m,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${m.name} (details coming soon)"),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
