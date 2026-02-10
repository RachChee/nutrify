// lib/pages/view_menu.dart
// screen which displays a list of menu items
// the actual UI page!!

import 'package:flutter/material.dart';

import '../models/menu_item.dart'; // MenuItem type
import '../store/menu_store.dart'; // ✅ NEW: shared menu store
import '../theme/app_colors.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/patient_search_bar.dart';
import '../pages/add_menu_item.dart';
import '../widgets/add_new_button.dart';
import '../pages/menu_item_details.dart';

class ViewMenuPage extends StatefulWidget {
  const ViewMenuPage({super.key});

  @override
  State<ViewMenuPage> createState() => _ViewMenuPageState();
}

class _ViewMenuPageState extends State<ViewMenuPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<MenuItem> _filteredItems(List<MenuItem> allItems) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return allItems;

    return allItems.where((m) {
      final nameHit = m.name.toLowerCase().contains(q);
      final descHit = m.description.toLowerCase().contains(q);
      final tagHit = m.tags.any((t) => t.toLowerCase().contains(q));
      return nameHit || descHit || tagHit;
    }).toList();
  }

  Future<void> _openAddMenuItemPage() async {
    // ✅ AddMenuItemPage now returns bool (true if saved, false if cancelled)
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddMenuItemPage()),
    );

    if (changed == true) {
      setState(() {}); // ✅ rebuild to fetch latest MenuStore list

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Menu item added.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Always pull latest list from MenuStore (single source of truth)
    final allItems = MenuStore.instance.items;
    final items = _filteredItems(allItems);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          "Food Menu",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      floatingActionButton: AddNewButton(
        onPressed: _openAddMenuItemPage,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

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
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),

          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(
                child: Text(
                  "No menu items found.",
                  style: TextStyle(color: AppColors.textMuted),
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MenuItemDetailsPage(item: m),
                      ),
                    );
                  },
                ),
              ),
            ),

          const SizedBox(height: 90),
        ],
      ),
    );
  }
}
