import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/section_card.dart';

class CreateBeforeMealEntryPage extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;

  const CreateBeforeMealEntryPage({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
  });

  @override
  State<CreateBeforeMealEntryPage> createState() => _CreateBeforeMealEntryPageState();
}

class _CreateBeforeMealEntryPageState extends State<CreateBeforeMealEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  final _picker = ImagePicker();
  XFile? _picked;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _save() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    final combinedNotes = [
      'Title: ${_titleCtrl.text.trim()}',
      if (_remarksCtrl.text.trim().isNotEmpty) 'Remarks: ${_remarksCtrl.text.trim()}',
      if (_picked != null) 'Image: ${_picked!.path}',
    ].join('\n');

    final entry = MealEntry(
      patientId: widget.patient.id,
      day: dateOnly(widget.day),
      mealType: widget.mealType,
      phase: MealPhase.before,
      createdAt: DateTime.now(),
      notes: combinedNotes,
      percentEaten: null,
    );

    EntryStore.instance.upsert(entry);
    Navigator.pop(context, true);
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
        title: const Text("Before-meal Entry", style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              InfoCard(rows: [
                ("Date", _fmt(widget.day)),
                ("Patient", "${widget.patient.name} (Room ${widget.patient.room})"),
                ("Meal", widget.mealType.label),
              ]),
              const SizedBox(height: 12),

              SectionCard(
                title: "Meal title *",
                child: Autocomplete<String>(
                  optionsBuilder: (TextEditingValue value) {
                    final q = value.text.trim().toLowerCase();
                    if (q.isEmpty) return mealSuggestions;
                    return mealSuggestions.where((m) => m.toLowerCase().contains(q));
                  },
                  onSelected: (selection) => _titleCtrl.text = selection,
                  fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                    if (textEditingController.text != _titleCtrl.text) {
                      textEditingController.text = _titleCtrl.text;
                      textEditingController.selection = TextSelection.fromPosition(
                        TextPosition(offset: textEditingController.text.length),
                      );
                    }

                    return TextFormField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      decoration: _dec("Search or select meal").copyWith(
                        suffixIcon: const Icon(Icons.arrow_drop_down),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty) ? "Title is required" : null,
                      onChanged: (v) => _titleCtrl.text = v,
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220, maxWidth: 420),
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: options.length,
                            itemBuilder: (_, i) {
                              final opt = options.elementAt(i);
                              return ListTile(
                                dense: true,
                                title: Text(opt),
                                onTap: () => onSelected(opt),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              SectionCard(
                title: "Additional remarks (optional)",
                child: TextFormField(
                  controller: _remarksCtrl,
                  maxLines: 3,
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _save,
                  child: const Text("Save Entry", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
