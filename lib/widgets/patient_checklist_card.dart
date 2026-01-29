import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import 'meal_badge.dart';

class PatientChecklistCard extends StatelessWidget {
  final Patient patient;
  final DateTime day;
  final void Function(MealType) onTapMeal;

  const PatientChecklistCard({
    super.key,
    required this.patient,
    required this.day,
    required this.onTapMeal,
  });

  String get _initials {
    return patient.name
        .split(RegExp(r"\s+"))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final progresses = MealType.values.map((m) => mealProgressFor(patientId: patient.id, day: day, meal: m)).toList();
    final needsWork = progresses.any((p) => p != MealProgress.complete);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: needsWork ? const Color(0xFFF9FAFB) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(color: Color(0xFFDBEAFE), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text(_initials, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient.name, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                    const SizedBox(height: 2),
                    Text("Room ${patient.room}", style: const TextStyle(color: Color(0xFF6B7280))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: MealType.values.map((m) {
              final progress = mealProgressFor(patientId: patient.id, day: day, meal: m);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: MealBadge(
                  letter: m.short,
                  progress: progress,
                  onTap: () => onTapMeal(m),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
