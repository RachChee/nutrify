// lib/pages/add_menu_item.dart
// full screen of form UI + save button
// TO NOTE: there is no persistent storage due to lack of database.

import 'package:flutter/material.dart';

import '../models/menu_item.dart';
import '../store/menu_store.dart'; // ✅ NEW: store import
import '../theme/app_colors.dart';
import '../widgets/image_picker.dart';

class AddMenuItemPage extends StatefulWidget {
  const AddMenuItemPage({super.key});

  @override
  State<AddMenuItemPage> createState() => _AddMenuItemPageState();
}

class _AddMenuItemPageState extends State<AddMenuItemPage> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController(); // comma-separated tags

  String? _imagePath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final tagsRaw = _tagsCtrl.text.trim();

    if (name.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in name and description.")),
      );
      return;
    }

    // Convert "Halal, Soft Diet" -> ["Halal", "Soft Diet"]
    final tags = tagsRaw.isEmpty
        ? <String>[]
        : tagsRaw
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final newItem = MenuItem(
      name: name,
      description: desc,
      tags: tags,
      imagePath: _imagePath,
    );

    // ✅ NEW: save into MenuStore (single source of truth)
    MenuStore.instance.add(newItem);

    // ✅ Return "changed = true" so previous page can refresh
    Navigator.pop(context, true);
  }

  void _cancel() {
    Navigator.pop(context, false); // ✅ return false explicitly
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "Add Menu Item",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _cancel,
          tooltip: "Cancel",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ImagePickerWidget(
              imagePath: _imagePath,
              emptyStateText: "Add a photo of the dish",
              onImageSelected: (path) {
                setState(() {
                  _imagePath = path;
                });
              },
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: "Name",
                hintText: "e.g. Chicken Porridge",
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _descCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: "Description",
                hintText: "e.g. Warm, soft diet option",
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _tagsCtrl,
              decoration: const InputDecoration(
                labelText: "Tags (comma separated)",
                hintText: "e.g. Halal, Soft Diet, Low Oil",
              ),
            ),

            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _cancel,
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    child: const Text("Save"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
