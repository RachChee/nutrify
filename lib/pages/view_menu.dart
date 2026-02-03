// lib/pages/view_menu.dart
// screen which displays a list of menu items
// the actual UI page!!

import 'package:flutter/material.dart'; // flutter's core UI

import '../models/menu_item.dart'; // data (MenuItem + mockMenuItems)
import '../theme/app_colors.dart'; // the app design
import '../widgets/menu_item_card.dart'; // to reuse the item card
import '../widgets/patient_search_bar.dart'; // reuse rachel's search bar
import '../pages/add_menu_item.dart'; // add menu item page
import '../widgets/add_new_button.dart'; // bottom right add new button widget
import '../pages/menu_item_details.dart';


class ViewMenuPage extends StatefulWidget {
  const ViewMenuPage({super.key});

  @override
  State<ViewMenuPage> createState() => _ViewMenuPageState();
}

class _ViewMenuPageState extends State<ViewMenuPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  late List<MenuItem> _allItems;

  @override
  void initState() {
    super.initState();
    _allItems = List<MenuItem>.from(mockMenuItems);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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

  Future<void> _openAddMenuItemPage() async {
    final newItem = await Navigator.push<MenuItem>(
      context,
      MaterialPageRoute(builder: (_) => const AddMenuItemPage()),
    );

    if (newItem != null) {
      setState(() {
        _allItems.insert(0, newItem);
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
        foregroundColor: AppColors.textDark,
        elevation: 0,
        title: const Text(
          "Food Menu",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),

      //Reusable widget button (from add_new_button.dart)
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

          // space so last card won't be blocked by FAB
          const SizedBox(height: 90),
        ],
      ),
    );
  }
}