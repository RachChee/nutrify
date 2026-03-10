import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/meal_entry.dart';
import '../models/menu_item.dart';
import '../models/patient.dart';
import '../store/menu_store.dart';
import '../theme/app_colors.dart';
import '../pages/processing_after_meal.dart';

class EditMealEntryPage extends StatefulWidget {
  final int mealEntryId;
  final int currentNurseId;

  const EditMealEntryPage({
    super.key,
    required this.mealEntryId,
    required this.currentNurseId,
  });

  @override
  State<EditMealEntryPage> createState() => _EditMealEntryPageState();
}

class _EditMealEntryPageState extends State<EditMealEntryPage> {
  final _notesCtrl = TextEditingController();
  final _picker = ImagePicker();

  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _entryRow;
  Patient? _patient;

  late DateTime _mealDate;
  late String _mealTypeDb;

  int? _existingFoodId;
  String? _existingFoodName;
  int _existingPercentEaten = 0;
  String? _existingAfterImage;
  int? _existingNurseId;

  MenuItem? _selectedMenuItem;
  String? _afterImagePathOrUrl;
  bool _imageRemoved = false;

  bool _isLoadingMenu = true;
  List<MenuItem> _availableMenuItems = [];

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final row = await Supabase.instance.client
          .from('meal_entry')
          .select('''
            meal_entry_id,
            patient_id,
            nurse_id,
            food_id,
            meal_type,
            meal_date,
            after_image_url,
            estimated_consumption_percentage,
            notes
          ''')
          .eq('meal_entry_id', widget.mealEntryId)
          .single();

      _entryRow = row;

      final patientId = row['patient_id'];
      _existingNurseId = row['nurse_id'] as int?;
      _existingFoodId = row['food_id'] as int?;
      _existingAfterImage = row['after_image_url']?.toString();
      _existingPercentEaten =
          (row['estimated_consumption_percentage'] as num?)?.round() ?? 0;

      _mealTypeDb = (row['meal_type']?.toString() ?? '').toLowerCase();
      _mealDate = DateTime.tryParse(row['meal_date']?.toString() ?? '') ??
          DateTime.now();

      _notesCtrl.text = row['notes']?.toString() ?? '';

      final pRow = await Supabase.instance.client
          .from('patients')
          .select('patient_id, name, block, floor, room, bed')
          .eq('patient_id', patientId)
          .single();

      _patient = Patient(
        id: (pRow['patient_id']).toString(),
        name: (pRow['name'] ?? '').toString(),
        block: (pRow['block'] ?? '').toString(),
        floor: (pRow['floor'] ?? '').toString(),
        roomNo: (pRow['room'] ?? '').toString(),
        bed: (pRow['bed'] ?? '').toString(),
      );

      await _loadMenuItemsFiltered();

      if (_existingFoodId != null && _availableMenuItems.isNotEmpty) {
        _selectedMenuItem = _availableMenuItems.firstWhere(
          (m) => m.id == _existingFoodId,
          orElse: () => _availableMenuItems.first,
        );
        _existingFoodName = _selectedMenuItem?.name;
      } else if (_availableMenuItems.isNotEmpty) {
        _selectedMenuItem = _availableMenuItems.first;
      }

      _afterImagePathOrUrl = _existingAfterImage;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMenuItemsFiltered() async {
    setState(() => _isLoadingMenu = true);
    try {
      final items = await MenuStore.instance.getItemsForMealType(_mealTypeDb);
      setState(() {
        _availableMenuItems = items;
        _isLoadingMenu = false;
      });
    } catch (e) {
      setState(() {
        _availableMenuItems = [];
        _isLoadingMenu = false;
      });
    }
  }

  String _fmtDate(DateTime d) => DateFormat('d MMM yyyy').format(d);

  String _mealTypeLabel(String db) {
    switch (db.toLowerCase()) {
      case 'breakfast':
        return 'Breakfast';
      case 'lunch':
        return 'Lunch';
      case 'dinner':
        return 'Dinner';
      default:
        return db;
    }
  }

  bool _isNetworkImage(String? s) =>
      s != null && (s.startsWith('http://') || s.startsWith('https://'));

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF475569),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withValues(alpha: 0.2),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF64748B)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _pickReplaceImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined, color: Colors.white),
              title: const Text("Take photo", style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined, color: Colors.white),
              title: const Text("Choose from gallery", style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return;

    final xfile = await _picker.pickImage(source: source, imageQuality: 85);
    if (xfile == null) return;

    if (!mounted) return;
    setState(() {
      _afterImagePathOrUrl = xfile.path;
      _imageRemoved = false;
    });
  }

  void _removeImage() {
    setState(() {
      _afterImagePathOrUrl = null;
      _imageRemoved = true;
    });
  }

  bool get _foodChanged {
    final newId = _selectedMenuItem?.id;
    return newId != null && newId != _existingFoodId;
  }

  bool get _imageChanged {
    if (_imageRemoved &&
        (_existingAfterImage != null && _existingAfterImage!.isNotEmpty)) {
      return true;
    }
    final a = _existingAfterImage ?? '';
    final b = _afterImagePathOrUrl ?? '';
    return a != b;
  }

  bool get _notesChanged =>
      (_notesCtrl.text.trim()) != ((_entryRow?['notes'] ?? '').toString());

  Future<void> _saveChanges() async {
    if (_saving) return;

    if (_availableMenuItems.isNotEmpty && _selectedMenuItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a food item.")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final newFoodId = _selectedMenuItem?.id;

      if (_foodChanged || _imageChanged) {
        final confirmed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => ProcessingAfterMealPage(
              imagePath: _afterImagePathOrUrl,
              patientId: _patient!.id,
              day: _mealDate,
              mealType: _mealTypeFromDb(_mealTypeDb),
              notes: _notesCtrl.text.trim(),
              selectedMeal:
                  _selectedMenuItem?.name ?? (_existingFoodName ?? ''),
              foodId: newFoodId ?? _existingFoodId,
            ),
          ),
        );

        if (confirmed != true) {
          setState(() => _saving = false);
          return;
        }
      }

      final update = <String, dynamic>{
        'food_id': newFoodId ?? _existingFoodId,
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        'after_image_url': _afterImagePathOrUrl,
        'nurse_id': widget.currentNurseId,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (_imageRemoved) {
        update['after_image_url'] = null;
      }

      await Supabase.instance.client
          .from('meal_entry')
          .update(update)
          .eq('meal_entry_id', widget.mealEntryId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved successfully.")),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Save failed: $e")),
      );
      setState(() => _saving = false);
      return;
    }

    if (mounted) setState(() => _saving = false);
  }

  MealType _mealTypeFromDb(String db) {
    switch (db.toLowerCase()) {
      case 'breakfast':
        return MealType.breakfast;
      case 'lunch':
        return MealType.lunch;
      case 'dinner':
        return MealType.dinner;
      default:
        return MealType.breakfast;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.paleYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          title: const Text("Edit meal entry",
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.paleYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          title: const Text("Edit meal entry",
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Failed to load entry:\n$_error",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      );
    }

    final patientName = _patient?.name ?? '—';
    final patientLoc = _patient?.roomDisplay ?? '—';
    final headerLine = "${_mealTypeLabel(_mealTypeDb)} • ${_fmtDate(_mealDate)}";

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("Edit meal entry",
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2DD4BF),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _saving ? null : _saveChanges,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Text(
                      "Save changes",
                      style: TextStyle(
                          fontWeight: FontWeight.w900, color: Colors.black),
                    ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Patient card
          _card(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patientName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        patientLoc,
                        style: const TextStyle(color: Color(0xFFCBD5E1)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2DD4BF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    "ID ${_patient?.id ?? ''}",
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // After image card
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("After image",
                    style: TextStyle(
                        fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _afterImagePathOrUrl == null ||
                          _afterImagePathOrUrl!.isEmpty
                      ? Container(
                          height: 190,
                          width: double.infinity,
                          alignment: Alignment.center,
                          color: const Color(0xFF1E293B),
                          child: const Text(
                            "No image",
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        )
                      : _isNetworkImage(_afterImagePathOrUrl)
                          ? Image.network(
                              _afterImagePathOrUrl!,
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(_afterImagePathOrUrl!),
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickReplaceImage,
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: const Text("Replace"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _removeImage,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text("Remove"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Meal entry card
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Meal entry",
                    style: TextStyle(
                        fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  headerLine,
                  style: const TextStyle(color: Color(0xFFCBD5E1)),
                ),
                const SizedBox(height: 14),

                const Text("Food item",
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 8),
                _isLoadingMenu
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: LinearProgressIndicator(
                          color: Color(0xFF2DD4BF),
                          backgroundColor: Color(0xFF1E293B),
                        ),
                      )
                    : _availableMenuItems.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              "No menu items available for this meal type.",
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          )
                        : DropdownButtonFormField<MenuItem>(
                            value: _selectedMenuItem,
                            dropdownColor: const Color(0xFF1E293B),
                            hint: const Text("Select Food",
                                style: TextStyle(color: Color(0xFF64748B))),
                            style: const TextStyle(color: Colors.white),
                            icon: const Icon(Icons.keyboard_arrow_down,
                                color: Color(0xFF94A3B8)),
                            items: _availableMenuItems
                                .map(
                                  (item) => DropdownMenuItem<MenuItem>(
                                    value: item,
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedMenuItem = val),
                            decoration: _dec("Select Food"),
                            isExpanded: true,
                          ),

                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Estimated eaten",
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(
                      "${_existingPercentEaten.clamp(0, 100)}%",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_existingPercentEaten.clamp(0, 100)) / 100.0,
                    minHeight: 8,
                    color: const Color(0xFF2DD4BF),
                    backgroundColor: const Color(0xFF1E293B),
                  ),
                ),

                const SizedBox(height: 14),

                const Text("Notes (optional)",
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: _dec("Enter notes"),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Text("Logged by",
                        style: TextStyle(color: Color(0xFFCBD5E1))),
                    const Spacer(),
                    Text(
                      _existingNurseId == null
                          ? "—"
                          : "Nurse $_existingNurseId",
                      style: const TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 90),
        ],
      ),
    );
  }
}