import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/info_card.dart';
import '../widgets/section_card.dart';

class CreateAfterMealEntryPage extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;
  final MealEntry beforeEntry;

  const CreateAfterMealEntryPage({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
    required this.beforeEntry,
  });

  @override
  State<CreateAfterMealEntryPage> createState() => _CreateAfterMealEntryPageState();
}

class _CreateAfterMealEntryPageState extends State<CreateAfterMealEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _remarksCtrl = TextEditingController();

  final _picker = ImagePicker();
  XFile? _picked;

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String get _mealTitle {
    final t = extractLineValue(widget.beforeEntry.notes, 'Title:');
    return t.isEmpty ? '(No title)' : t;
  }

  Future<void> _pickFromGallery() async {
    final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (!mounted) return;
    setState(() => _picked = x);
  }

  Future<void> _pickFromCamera() async {
    final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (!mounted) return;
    setState(() => _picked = x);
  }

  void _save() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    final combinedNotes = [
      'Title: $_mealTitle',
      if (_remarksCtrl.text.trim().isNotEmpty) 'Remarks: ${_remarksCtrl.text.trim()}',
      if (_picked != null) 'Image: ${_picked!.path}',
    ].join('\n');

    final entry = MealEntry(
      patientId: widget.patient.id,
      day: dateOnly(widget.day),
      mealType: widget.mealType,
      phase: MealPhase.after,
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
        title: const Text("After-meal Entry", style: TextStyle(fontWeight: FontWeight.w800)),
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
                ("Meal title", _mealTitle),
              ]),
              const SizedBox(height: 12),

              SectionCard(
                title: "Upload image (after-meal)",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: _picked == null
                          ? const Center(child: Icon(Icons.image_outlined, size: 44, color: Colors.grey))
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(File(_picked!.path), fit: BoxFit.cover),
                            ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickFromGallery,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text("Gallery"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickFromCamera,
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text("Camera"),
                          ),
                        ),
                      ],
                    ),
                  ],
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
