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

  // Multi-select
  final Set<String> _selectedTags = {};
  final Set<String> _selectedMealTypes = {};

  String? _imagePath;
  bool _isSaving = false;

  // ✅ Grouped tag options (for expandable dropdown sections)
  static const Map<String, List<String>> _tagGroups = {
    "Dietary Tags": ["Halal", "Vegetarian", "Vegan"],
    "Nutrition Tags": ["Low Salt", "Low Sugar", "Low Oil", "Diabetic Friendly", "High Protein"],
    "Texture Tags": ["Soft Diet", "Pureed", "Liquid", "Easy to Chew"],
    "Allergy/Restriction Tags": ["Gluten-Free", "Dairy-Free", "Nut-Free"],
  };

  // ✅ Fixed meal types
  static const List<String> _mealTypeOptions = ["breakfast", "lunch", "dinner"];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    if (name.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in name and description.")),
      );
      return;
    }

    if (_selectedMealTypes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one meal type.")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final tags = _selectedTags.toList();
      final mealTypes = _selectedMealTypes.toList();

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

      final success = await MenuStore.instance.addAsync(
        MenuItem(
          name: name,
          description: desc,
          tags: tags,
          imagePath: imageUrl,
        ),
        mealTypes: mealTypes,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to save menu item. Please try again.")),
        );
        setState(() => _isSaving = false);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error saving menu item: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
      setState(() => _isSaving = false);
    }
  }

  void _cancel() {
    Navigator.pop(context, false);
  }

  // ✅ Left-aligned chip wrap (fixes the "centralized" look)
  Widget _buildChipWrap({
    required List<String> options,
    required Set<String> selected,
    required void Function(String opt, bool value) onChanged,
  }) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        alignment: WrapAlignment.start,
        runAlignment: WrapAlignment.start,
        spacing: 8,
        runSpacing: 8,
        children: options.map((opt) {
          final isSelected = selected.contains(opt);
          return FilterChip(
            label: Text(opt),
            selected: isSelected,
            onSelected: (v) => onChanged(opt, v),
          );
        }).toList(),
      ),
    );
  }

  // ✅ Expandable dropdown section for tag categories
  // (smaller font than the main "Tags" header)
  Widget _buildExpandableTagGroup({
    required String title,
    required List<String> options,
    required Set<String> selected,
    required void Function(String opt, bool value) onChanged,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.black.withOpacity(0.85),
          ),
        ),
        children: [
          _buildChipWrap(
            options: options,
            selected: selected,
            onChanged: onChanged,
          ),
        ],
      ),
    );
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
          : SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: "Description *",
                          hintText: "e.g. Warm, soft diet option",
                        ),
                      ),
                      const SizedBox(height: 18),

                      // ✅ Meal Types (left-aligned)
                      const Text(
                        "Meal Types *",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Select at least one: breakfast, lunch, dinner",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildChipWrap(
                        options: _mealTypeOptions,
                        selected: _selectedMealTypes,
                        onChanged: (t, v) {
                          setState(() {
                            if (v) {
                              _selectedMealTypes.add(t);
                            } else {
                              _selectedMealTypes.remove(t);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 18),

                      // ✅ Tags with expandable dropdowns
                      const Text(
                        "Tags",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),

                      ..._tagGroups.entries.map((entry) {
                        return _buildExpandableTagGroup(
                          title: entry.key,
                          options: entry.value,
                          selected: _selectedTags,
                          onChanged: (t, v) {
                            setState(() {
                              if (v) {
                                _selectedTags.add(t);
                              } else {
                                _selectedTags.remove(t);
                              }
                            });
                          },
                        );
                      }).toList(),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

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
      ),
    );
  }
}
