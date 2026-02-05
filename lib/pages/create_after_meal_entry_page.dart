import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/section_card.dart';
import '../widgets/image_picker.dart';
import '../store/menu_store.dart';

// ✅ Processing page (make sure filename matches)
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
  State<CreateAfterMealEntryPage> createState() => _CreateAfterMealEntryPageState();
}

class _CreateAfterMealEntryPageState extends State<CreateAfterMealEntryPage> {
  final TextEditingController notesCtrl = TextEditingController();
  String? selectedMeal;
  String? imagePath;

  @override
  void initState() {
    super.initState();

    // Load existing entry if available (for editing view)
    final existingEntry = EntryStore.instance.get(
      widget.patient.id,
      widget.day,
      widget.mealType,
    );

    if (existingEntry != null) {
      notesCtrl.text = existingEntry.notes ?? '';
      selectedMeal = existingEntry.selectedMeal;
      // If you later store imagePath in MealEntry, you can load here too:
      // imagePath = existingEntry.imagePath;
    }
  }

  @override
  void dispose() {
    notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // Require meal title
    if (selectedMeal == null || selectedMeal!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a meal title.")),
      );
      return;
    }

    // ✅ DO NOT save/upsert here.
    // Only commit when user presses "Done" on the final result page.

    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProcessingAfterMealPage(
          imagePath: imagePath,

          // identify which entry to save to
          patientId: widget.patient.id,
          day: widget.day,
          mealType: widget.mealType,

          // draft info to commit if user presses Done
          notes: notesCtrl.text.trim(),
          selectedMeal: selectedMeal!,
        ),
      ),
    );

    // ✅ Only if user pressed Done (confirmed == true)
    // then close this page and tell main page to refresh (timer -> tick)
    if (confirmed == true && mounted) {
      Navigator.pop(context, true);
    }
    // If confirmed is null/false, do nothing (user backed out) -> no save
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
        title: const Text(
          "Meal Entry",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            InfoCard(rows: [
              ("Date", _fmt(widget.day)),
              ("Patient", "${widget.patient.name} (${widget.patient.room})"),
              ("Meal", widget.mealType.label),
            ]),
            const SizedBox(height: 12),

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
                decoration: _dec("Enter remarks"),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightMint,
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
