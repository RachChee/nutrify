import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../store/menu_store.dart';
import '../theme/app_colors.dart';
import '../widgets/image_picker.dart';
import '../services/image_upload_service.dart';

class AddMenuItemPage extends StatefulWidget {
  const AddMenuItemPage({super.key});

  @override
  State<AddMenuItemPage> createState() => _AddMenuItemPageState();
}

class _AddMenuItemPageState extends State<AddMenuItemPage> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController(); // comma-separated tags
  final _mealTypesCtrl = TextEditingController(); // NEW: meal types

  String? _imagePath;
  bool _isSaving = false; // NEW: Track upload progress

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    _mealTypesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final tagsRaw = _tagsCtrl.text.trim();
    final mealTypesRaw = _mealTypesCtrl.text.trim();

    if (name.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in name and description.")),
      );
      return;
    }

    // Validate meal types
    if (mealTypesRaw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please specify meal types (breakfast, lunch, dinner)")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Convert "Halal, Soft Diet" -> ["Halal", "Soft Diet"]
      final tags = tagsRaw.isEmpty
          ? <String>[]
          : tagsRaw.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();

      // Convert "breakfast, lunch" -> ["breakfast", "lunch"]
      final mealTypes = mealTypesRaw
          .split(',')
          .map((t) => t.trim().toLowerCase())
          .where((t) => t.isNotEmpty)
          .toList();

      // Upload image to Supabase Storage if provided
      String? imageUrl;
      if (_imagePath != null && _imagePath!.isNotEmpty) {
        imageUrl = await ImageUploadService.uploadMenuImageFromPath(_imagePath!);
        
        if (imageUrl == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Failed to upload image. Please try again.")),
            );
          }
          setState(() => _isSaving = false);
          return;
        }
      }

      // Save to Supabase via MenuStore
      final success = await MenuStore.instance.addAsync(
        MenuItem(
          name: name,
          description: desc,
          tags: tags,
          imagePath: imageUrl, // Now stores Supabase URL instead of local path
        ),
        mealTypes: mealTypes,
      );

      if (mounted) {
        if (success) {
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to save menu item. Please try again.")),
          );
          setState(() => _isSaving = false);
        }
      }
    } catch (e) {
      print('Error saving menu item: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  void _cancel() {
    Navigator.pop(context, false);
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
          onPressed: _isSaving ? null : _cancel,
          tooltip: "Cancel",
        ),
      ),
      body: _isSaving
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Uploading image and saving..."),
                ],
              ),
            )
          : Padding(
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
                      labelText: "Name *",
                      hintText: "e.g. Chicken Porridge",
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _descCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: "Description *",
                      hintText: "e.g. Warm, soft diet option",
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _tagsCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: "Tags (comma separated)",
                      hintText: "e.g. Halal, Soft Diet, Low Oil",
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _mealTypesCtrl,
                    decoration: const InputDecoration(
                      labelText: "Meal Types * (comma separated)",
                      hintText: "e.g. breakfast, lunch, dinner",
                      helperText: "Enter: breakfast, lunch, and/or dinner",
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