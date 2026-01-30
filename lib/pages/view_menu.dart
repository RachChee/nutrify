// lib/pages/view_menu.dart

import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../theme/app_colors.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/patient_search_bar.dart'; // reusing existing widget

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

  List<MenuItem> _filteredItems() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return mockMenuItems;

    return mockMenuItems.where((m) {
      final nameHit = m.name.toLowerCase().contains(q);
      final descHit = m.description.toLowerCase().contains(q);
      final tagHit = m.tags.any((t) => t.toLowerCase().contains(q));
      return nameHit || descHit || tagHit;
    }).toList();
  }

  void _showAddComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Add menu item (coming soon)")),
    );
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
            onPressed: _showAddComingSoon,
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
                      SnackBar(content: Text("${m.name} (details coming soon)")),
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
