import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/section_card.dart';
import '../widgets/image_picker.dart';
import '../store/menu_store.dart';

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
  State<CreateAfterMealEntryPage> createState() => _CreateAfterMealEntryPageState();
}

class _CreateAfterMealEntryPageState extends State<CreateAfterMealEntryPage> {
  final TextEditingController notesCtrl = TextEditingController();
  String? selectedMeal;
  String? imagePath;

  @override
  void initState() {
    super.initState();
    // Load existing entry if available
    final existingEntry = EntryStore.instance.get(
      widget.patient.id,
      widget.day,
      widget.mealType,
    );
    if (existingEntry != null) {
      notesCtrl.text = existingEntry.notes ?? '';
      selectedMeal = existingEntry.selectedMeal;
    }
  }

  @override
  void dispose() {
    notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final entry = MealEntry(
      patientId: widget.patient.id,
      day: dateOnly(widget.day),
      mealType: widget.mealType,
      createdAt: DateTime.now(),
      notes: notesCtrl.text.trim(),
      percentEaten: null,
      selectedMeal: selectedMeal,
    );
    EntryStore.instance.upsert(entry);
    Navigator.pop(context, true);
  }

  String _fmt(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("Meal Entry", style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Info card with date, patient, meal
            InfoCard(rows: [
              ("Date", _fmt(widget.day)),
              ("Patient", "${widget.patient.name} (${widget.patient.room})"),
              ("Meal", widget.mealType.label),
            ]),
            
            const SizedBox(height: 12),

            // Meal title dropdown
            SectionCard(
              title: "Meal title *",
              child: DropdownButtonFormField<String>(
                value: selectedMeal,
                hint: const Text("Select Food"),
                items: MenuStore.instance.mealNames
                    .map((name) => DropdownMenuItem<String>(
                          value: name,
                          child: Text(name),
                        ))
                    .toList(),
                onChanged: (val) => setState(() => selectedMeal = val),
                decoration: _dec("Select Food"),
              ),
            ),

            const SizedBox(height: 12),

            // Upload image section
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

            // Additional remarks
            SectionCard(
              title: "Additional remarks (optional)",
              child: TextField(
                controller: notesCtrl,
                maxLines: 4,
                decoration: _dec("Enter remarks"),
              ),
            ),

            const SizedBox(height: 16),

            // Save button
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightMint,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _save,
                child: const Text(
                  "Save Entry",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}