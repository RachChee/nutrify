import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';

class PhaseEntryForm extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;
  final MealPhase phase;
  final MealEntry? existing;

  const PhaseEntryForm({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
    required this.phase,
    required this.existing,
  });

  @override
  State<PhaseEntryForm> createState() => _PhaseEntryFormState();
}

class _PhaseEntryFormState extends State<PhaseEntryForm> {
  final TextEditingController notesCtrl = TextEditingController();
  double percent = 100;

  @override
  void initState() {
    super.initState();
    notesCtrl.text = widget.existing?.notes ?? '';
    percent = (widget.existing?.percentEaten ?? 100).toDouble();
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
      phase: widget.phase,
      createdAt: DateTime.now(),
      notes: notesCtrl.text.trim(),
      percentEaten: widget.phase == MealPhase.after ? percent.round() : null,
    );
    EntryStore.instance.upsert(entry);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 14, bottom: bottom + 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${widget.phase.label} • ${widget.patient.name} • ${widget.mealType.label}",
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.phase == MealPhase.after) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Percent eaten: ${percent.round()}%", style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              Slider(
                value: percent,
                min: 0,
                max: 100,
                divisions: 20,
                onChanged: (v) => setState(() => percent = v),
              ),
            ],
            TextField(
              controller: notesCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Notes",
                filled: true,
                fillColor: const Color(0xFFF3F4F6),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.lightMint,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _save,
                child: const Text("Save", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
