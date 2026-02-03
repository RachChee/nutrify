import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/sheet_card.dart';
import '../pages/create_after_meal_entry_page.dart';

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
    final existing = EntryStore.instance.get(
      patient.id,
      day,
      mealType,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SheetCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${patient.name} • ${mealType.label}",
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                existing == null ? "Not logged yet" : "Entry exists",
                style: const TextStyle(color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightMint,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    final saved = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateAfterMealEntryPage(
                          patient: patient,
                          day: day,
                          mealType: mealType,
                        ),
                      ),
                    );
                    if (saved == true && context.mounted) {
                      Navigator.pop(context, true);
                    }
                  },
                  child: Text(
                    existing == null ? "Create Entry" : "Edit Entry",
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
