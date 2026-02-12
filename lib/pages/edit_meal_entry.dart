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

  // Loaded from DB
  Map<String, dynamic>? _entryRow;
  Patient? _patient;

  // Meal context
  late DateTime _mealDate;
  late String _mealTypeDb; // "breakfast" / "lunch" / "dinner"

  // Existing values
  int? _existingFoodId;
  String? _existingFoodName;
  int _existingPercentEaten = 0;
  String? _existingAfterImage; // may be URL or local path
  int? _existingNurseId;

  // Editable values
  MenuItem? _selectedMenuItem;
  String? _afterImagePathOrUrl; // can be local path or url
  bool _imageRemoved = false;

  // Menu loading
  bool _isLoadingMenu = true;
  List<MenuItem> _availableMenuItems = [];

  // Change tracking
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

  // ----------------------------
  // Load entry + patient + menu
  // ----------------------------
  Future<void> _loadAll() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      // 1) Load meal_entry (and patient via relationship if you have it)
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

      // 2) Load patient
      final pRow = await Supabase.instance.client
          .from('patients')
          .select('patient_id, name, block, floor, room, bed')
          .eq('patient_id', patientId)
          .single();

      _patient = Patient(
        id: (pRow['patient_id']).toString(),
        name: (pRow['name'] ?? '').toString(),
        room: _formatLocation(
          block: pRow['block']?.toString(),
          floor: pRow['floor']?.toString(),
          room: pRow['room']?.toString(),
          bed: pRow['bed']?.toString(),
        ),
      );

      // 3) Load menu items filtered by meal type (same as Create page)
      await _loadMenuItemsFiltered();

      // 4) Set selected menu item based on existing food_id
      if (_existingFoodId != null && _availableMenuItems.isNotEmpty) {
        _selectedMenuItem = _availableMenuItems.firstWhere(
              (m) => m.id == _existingFoodId,
          orElse: () => _availableMenuItems.first,
        );
        _existingFoodName = _selectedMenuItem?.name;
      } else if (_availableMenuItems.isNotEmpty) {
        // fallback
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
      // If your MenuStore expects dbValue like "breakfast/lunch/dinner"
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

  // ----------------------------
  // UI helpers
  // ----------------------------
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

  String _formatLocation({
    String? block,
    String? floor,
    String? room,
    String? bed,
  }) {
    final parts = <String>[];
    if ((block ?? '').trim().isNotEmpty) parts.add('Block ${block!.trim()}');
    if ((floor ?? '').trim().isNotEmpty) parts.add('L${floor!.trim()}');
    if ((room ?? '').trim().isNotEmpty) parts.add('Room ${room!.trim()}');
    if ((bed ?? '').trim().isNotEmpty) parts.add('Bed ${bed!.trim()}');
    return parts.isEmpty ? '—' : parts.join(' • ');
  }

  bool _isNetworkImage(String? s) =>
      s != null && (s.startsWith('http://') || s.startsWith('https://'));

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.06),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF3F4F6),
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  // ----------------------------
  // Replace image: camera/gallery
  // ----------------------------
  Future<void> _pickReplaceImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text("Take photo"),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: const Text("Choose from gallery"),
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

  // ----------------------------
  // Decide whether to rerun model
  // ----------------------------
  bool get _foodChanged {
    final newId = _selectedMenuItem?.id;
    return newId != null && newId != _existingFoodId;
  }

  bool get _imageChanged {
    // If removed or changed path/url
    if (_imageRemoved && (_existingAfterImage != null && _existingAfterImage!.isNotEmpty)) {
      return true;
    }
    final a = _existingAfterImage ?? '';
    final b = _afterImagePathOrUrl ?? '';
    return a != b;
  }

  bool get _notesChanged => (_notesCtrl.text.trim()) != ((_entryRow?['notes'] ?? '').toString());

  // ----------------------------
  // Save
  // ----------------------------
  Future<void> _saveChanges() async {
    if (_saving) return;

    // food required (same as create)
    if (_availableMenuItems.isNotEmpty && _selectedMenuItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a food item.")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final newFoodId = _selectedMenuItem?.id;

      // If food OR image changed -> rerun processing + result (logical)
      if (_foodChanged || _imageChanged) {
        final confirmed = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => ProcessingAfterMealPage(
              imagePath: _afterImagePathOrUrl, // local path likely
              patientId: _patient!.id,
              day: _mealDate,
              mealType: _mealTypeFromDb(_mealTypeDb),
              notes: _notesCtrl.text.trim(),
              selectedMeal: _selectedMenuItem?.name ?? (_existingFoodName ?? ''),
              foodId: newFoodId ?? _existingFoodId,
            ),
          ),
        );

        if (confirmed == true && mounted) {
          // ProcessingAfterMealPage + AfterMealResultPage flow should have written the entry.
          // But since you're now Supabase-based, ensure DB update below still happens for food + notes + image.
          // We keep it consistent by updating the row too.
        } else {
          // user cancelled out from processing/result
          setState(() => _saving = false);
          return;
        }
      }

      // Update DB (notes/food/image). Percent eaten is READ-ONLY here.
      final update = <String, dynamic>{
        'food_id': newFoodId ?? _existingFoodId,
        'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        'after_image_url': _afterImagePathOrUrl, // if you later upload to storage, store URL here
        // Nurse automation: treat nurse_id as "last updated by"
        'nurse_id': widget.currentNurseId,
        'updated_at': DateTime.now().toIso8601String(),
      };

      // If image removed, set to null explicitly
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

  // Convert db string to your enum MealType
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

  // ----------------------------
  // UI
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.paleYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          title: const Text("Edit meal entry", style: TextStyle(fontWeight: FontWeight.w800)),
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
          title: const Text("Edit meal entry", style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text("Failed to load entry:\n$_error"),
          ),
        ),
      );
    }

    final patientName = _patient?.name ?? '—';
    final patientLoc = _patient?.room ?? '—';

    final headerLine = "${_mealTypeLabel(_mealTypeDb)} • ${_fmtDate(_mealDate)}";

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("Edit meal entry", style: TextStyle(fontWeight: FontWeight.w800)),
      ),

      // ✅ fixed bottom save button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lightMint,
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
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text(
                "Save changes",
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
              ),
            ),
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Patient card (read-only)
          _card(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patientName,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        patientLoc,
                        style: const TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.paleYellow.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    "ID ${_patient?.id ?? ''}",
                    style: const TextStyle(fontWeight: FontWeight.w800),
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
                const Text("After image", style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _afterImagePathOrUrl == null || _afterImagePathOrUrl!.isEmpty
                      ? Container(
                    height: 190,
                    width: double.infinity,
                    alignment: Alignment.center,
                    color: const Color(0xFFF3F4F6),
                    child: const Text("No image"),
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
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _removeImage,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text("Remove"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Meal entry card (editable only for meal logging fields)
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Meal entry", style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(
                  headerLine,
                  style: const TextStyle(color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 14),

                // Food item (filtered dropdown)
                const Text("Food item", style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                _isLoadingMenu
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: LinearProgressIndicator(),
                )
                    : _availableMenuItems.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    "No menu items available for this meal type.",
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                )
                    : DropdownButtonFormField<MenuItem>(
                  value: _selectedMenuItem,
                  hint: const Text("Select Food"),
                  items: _availableMenuItems
                      .map(
                        (item) => DropdownMenuItem<MenuItem>(
                      value: item,
                      child: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (val) => setState(() => _selectedMenuItem = val),
                  decoration: _dec("Select Food"),
                  isExpanded: true,
                ),

                const SizedBox(height: 14),

                // Estimated eaten (READ ONLY)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Estimated eaten", style: TextStyle(fontWeight: FontWeight.w800)),
                    Text("${_existingPercentEaten.clamp(0, 100)}%"),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (_existingPercentEaten.clamp(0, 100)) / 100.0,
                    minHeight: 8,
                  ),
                ),

                const SizedBox(height: 14),

                // Notes (editable)
                const Text("Notes (optional)", style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 4,
                  decoration: _dec("Enter notes"),
                ),

                const SizedBox(height: 6),

                // Logged by (read-only info)
                Row(
                  children: [
                    const Text("Logged by", style: TextStyle(color: Color(0xFF6B7280))),
                    const Spacer(),
                    Text(
                      _existingNurseId == null ? "—" : "Nurse ${_existingNurseId}",
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 90), // space for fixed button
        ],
      ),
    );
  }
}