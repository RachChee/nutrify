import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../models/menu_item.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/section_card.dart';
import '../widgets/image_picker.dart';
import '../store/menu_store.dart';
import '../pages/processing_after_meal.dart';

class CreateAfterMealEntryPage extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;

  const CreateAfterMealEntryPage({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
  });

  @override
  State<CreateAfterMealEntryPage> createState() =>
      _CreateAfterMealEntryPageState();
}

class _CreateAfterMealEntryPageState extends State<CreateAfterMealEntryPage> {
  final TextEditingController notesCtrl = TextEditingController();
  MenuItem? selectedMenuItem;
  String? imagePath;

  bool _isLoadingMenu = true;
  List<MenuItem> _availableMenuItems = [];

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _loadExistingEntry();
  }

  Future<void> _loadMenuItems() async {
    setState(() => _isLoadingMenu = true);

    try {
      final items = await MenuStore.instance.getItemsForMealType(
        widget.mealType.dbValue,
      );

      setState(() {
        _availableMenuItems = items;
        _isLoadingMenu = false;
      });
    } catch (e) {
      print('Error loading menu items: $e');
      setState(() => _isLoadingMenu = false);
    }
  }

  Future<void> _loadExistingEntry() async {
    final existingEntry = await EntryStore.instance.getAsync(
      widget.patient.id,
      widget.day,
      widget.mealType,
    );

    if (existingEntry != null && mounted) {
      setState(() {
        notesCtrl.text = existingEntry.notes ?? '';

        if (existingEntry.foodId != null) {
          selectedMenuItem = _availableMenuItems.firstWhere(
            (item) => item.id == existingEntry.foodId,
            orElse: () => _availableMenuItems.first,
          );
        }

        imagePath = existingEntry.afterImageUrl;
      });
    }
  }

  @override
  void dispose() {
    notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (selectedMenuItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a meal title.")),
      );
      return;
    }

    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProcessingAfterMealPage(
          imagePath: imagePath,
          patientId: widget.patient.id,
          day: widget.day,
          mealType: widget.mealType,
          notes: notesCtrl.text.trim(),
          selectedMeal: selectedMenuItem!.name,
          foodId: selectedMenuItem!.id,
        ),
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  String _fmt(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "Meal Entry",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: _isLoadingMenu
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  InfoCard(rows: [
                    ("Date", _fmt(widget.day)),
                    ("Patient",
                        "${widget.patient.name} (${widget.patient.roomDisplay})"),
                    ("Meal", widget.mealType.label),
                  ]),
                  const SizedBox(height: 12),

                  SectionCard(
                    title: "Meal title *",
                    child: _availableMenuItems.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Text(
                              "No menu items available for this meal type. Please add items in Food Menu.",
                              style: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          )
                        : DropdownButtonFormField<MenuItem>(
                            value: selectedMenuItem,
                            dropdownColor: const Color(0xFF1E293B),
                            hint: const Text(
                              "Select Food",
                              style: TextStyle(color: Color(0xFF64748B)),
                            ),
                            style: const TextStyle(color: Colors.white),
                            items: _availableMenuItems
                                .map((item) => DropdownMenuItem<MenuItem>(
                                      value: item,
                                      child: Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) =>
                                setState(() => selectedMenuItem = val),
                            decoration: _dec("Select Food"),
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),

                  SectionCard(
                    title: "Upload image",
                    child: ImagePickerWidget(
                      imagePath: imagePath,
                      onImageSelected: (path) {
                        setState(() {
                          imagePath = path;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  SectionCard(
                    title: "Additional remarks (optional)",
                    child: TextField(
                      controller: notesCtrl,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: _dec("Enter remarks"),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2DD4BF),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _save,
                      child: const Text(
                        "Continue",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}