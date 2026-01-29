import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/row_summary.dart';
import '../widgets/sheet_card.dart';
import '../pages/create_before_meal_entry_page.dart';
import '../pages/create_after_meal_entry_page.dart';
import 'phase_entry_form.dart';

class MealActionSheet extends StatelessWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;

  const MealActionSheet({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
  });

  @override
  Widget build(BuildContext context) {
    final before = EntryStore.instance.get(patient.id, day, mealType, MealPhase.before);
    final after = EntryStore.instance.get(patient.id, day, mealType, MealPhase.after);

    final progress = mealProgressFor(patientId: patient.id, day: day, meal: mealType);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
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
                "${patient.name} • ${mealType.label}",
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),

            if (progress == MealProgress.none)
              _CTAOnly(
                title: "Not logged yet",
                onPressed: () async {
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateBeforeMealEntryPage(
                        patient: patient,
                        day: day,
                        mealType: mealType,
                      ),
                    ),
                  );
                  if (saved == true && context.mounted) Navigator.pop(context, true);
                },
              ),

            if (progress == MealProgress.beforeOnly)
              _CTAWithSummary(
                summaryTitle: "Before-meal logged",
                summary: _entrySummary(before!),
                onPressed: () async {
                  final saved = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateAfterMealEntryPage(
                        patient: patient,
                        day: day,
                        mealType: mealType,
                        beforeEntry: before!,
                      ),
                    ),
                  );
                  if (saved == true && context.mounted) Navigator.pop(context, true);
                },
                onEditBefore: () async {
                  final saved = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PhaseEntryForm(
                      patient: patient,
                      day: day,
                      mealType: mealType,
                      phase: MealPhase.before,
                      existing: before,
                    ),
                  );
                  if (saved == true && context.mounted) Navigator.pop(context, true);
                },
              ),

            if (progress == MealProgress.complete)
              _BothLogged(
                before: before!,
                after: after!,
                onEditBefore: () async {
                  final saved = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PhaseEntryForm(
                      patient: patient,
                      day: day,
                      mealType: mealType,
                      phase: MealPhase.before,
                      existing: before,
                    ),
                  );
                  if (saved == true && context.mounted) Navigator.pop(context, true);
                },
                onEditAfter: () async {
                  final saved = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PhaseEntryForm(
                      patient: patient,
                      day: day,
                      mealType: mealType,
                      phase: MealPhase.after,
                      existing: after,
                    ),
                  );
                  if (saved == true && context.mounted) Navigator.pop(context, true);
                },
                onClose: () => Navigator.pop(context, false),
              ),
          ],
        ),
      ),
    );
  }

  String _entrySummary(MealEntry e) {
    final note = e.notes.isEmpty ? "No notes" : e.notes;
    final percent = e.phase == MealPhase.after ? (e.percentEaten ?? 0) : null;
    return percent == null ? note : "${percent}% eaten • $note";
  }
}

class _CTAOnly extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const _CTAOnly({required this.title, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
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
              onPressed: onPressed,
              child: const Text(
                "Create Before-meal Entry",
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CTAWithSummary extends StatelessWidget {
  final String summaryTitle;
  final String summary;
  final VoidCallback onPressed;
  final VoidCallback onEditBefore;

  const _CTAWithSummary({
    required this.summaryTitle,
    required this.summary,
    required this.onPressed,
    required this.onEditBefore,
  });

  @override
  Widget build(BuildContext context) {
    return SheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(summaryTitle, style: const TextStyle(fontWeight: FontWeight.w900))),
              TextButton(onPressed: onEditBefore, child: const Text("Edit")),
            ],
          ),
          Text(summary, style: const TextStyle(color: Color(0xFF6B7280))),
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
              onPressed: onPressed,
              child: const Text(
                "Create After-meal Entry",
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BothLogged extends StatelessWidget {
  final MealEntry before;
  final MealEntry after;
  final VoidCallback onEditBefore;
  final VoidCallback onEditAfter;
  final VoidCallback onClose;

  const _BothLogged({
    required this.before,
    required this.after,
    required this.onEditBefore,
    required this.onEditAfter,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return SheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Both logged", style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          RowSummary(
            title: "Before-meal",
            subtitle: before.notes.isEmpty ? "No notes" : before.notes,
            onEdit: onEditBefore,
          ),
          const SizedBox(height: 8),
          RowSummary(
            title: "After-meal",
            subtitle: after.notes.isEmpty ? "No notes" : after.notes,
            onEdit: onEditAfter,
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onClose,
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text("Close", style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }
}
