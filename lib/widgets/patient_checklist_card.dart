import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../store/entry_store.dart';
import 'meal_badge.dart';

class PatientChecklistCard extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final void Function(MealType) onTapMeal;

  const PatientChecklistCard({
    super.key,
    required this.patient,
    required this.day,
    required this.onTapMeal,
  });

  @override
  State<PatientChecklistCard> createState() => _PatientChecklistCardState();
}

class _PatientChecklistCardState extends State<PatientChecklistCard> {
  // Store meal progress for each meal type
  Map<MealType, MealProgress> _progresses = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgresses();
  }

  @override
  void didUpdateWidget(PatientChecklistCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload if patient or day changed
    if (oldWidget.patient.id != widget.patient.id || oldWidget.day != widget.day) {
      _loadProgresses();
    }
  }

  Future<void> _loadProgresses() async {
    setState(() => _isLoading = true);

    final progresses = <MealType, MealProgress>{};
    
    for (final mealType in MealType.values) {
      final progress = await mealProgressFor(
        patientId: widget.patient.id,
        day: widget.day,
        meal: mealType,
      );
      progresses[mealType] = progress;
    }

    if (mounted) {
      setState(() {
        _progresses = progresses;
        _isLoading = false;
      });
    }
  }

  String get _initials {
    return widget.patient.name
        .split(RegExp(r"\s+"))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final needsWork = _progresses.values.any((p) => p != MealProgress.complete);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: needsWork ? const Color(0xFFF9FAFB) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 6),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFDBEAFE),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _initials,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF374151),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.patient.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "Room ${widget.patient.room}",
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _isLoading
              ? const SizedBox(
                  height: 40,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : Row(
                  children: MealType.values.map((m) {
                    final progress = _progresses[m] ?? MealProgress.none;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: MealBadge(
                        letter: m.short,
                        progress: progress,
                        onTap: () async {
                          widget.onTapMeal(m);
                          // Reload progress after user returns from meal entry
                          await Future.delayed(const Duration(milliseconds: 500));
                          _loadProgresses();
                        },
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }
}