import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/meal_entry.dart';
import 'after_meal_result.dart';

class ProcessingAfterMealPage extends StatefulWidget {
  final String? imagePath;

  final String patientId;
  final DateTime day;
  final MealType mealType;

  final String notes;
  final String selectedMeal;
  final int? foodId; // NEW: food_id from database

  const ProcessingAfterMealPage({
    super.key,
    required this.imagePath,
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.notes,
    required this.selectedMeal,
    this.foodId, // NEW
  });

  @override
  State<ProcessingAfterMealPage> createState() => _ProcessingAfterMealPageState();
}

class _ProcessingAfterMealPageState extends State<ProcessingAfterMealPage> {
  double _progress = 0.0;
  Timer? _timer;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _startFakeProcessing();
  }

  void _startFakeProcessing() {
    _timer = Timer.periodic(const Duration(milliseconds: 180), (timer) {
      if (!mounted) return;

      setState(() {
        final inc = (_rng.nextInt(14) + 12) / 100.0; // 0.12 to 0.25
        _progress += inc;

        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          _finishProcessing();
        }
      });
    });
  }

  void _finishProcessing() {
    if (!mounted) return;

    // ✅ FINAL result is still restricted to your hardcoded choices
    const options = [0, 33, 66, 100];
    final fakePercent = options[_rng.nextInt(options.length)];

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AfterMealResultPage(
          imagePath: widget.imagePath,
          percentEaten: fakePercent,
          patientId: widget.patientId,
          day: widget.day,
          mealType: widget.mealType,
          notes: widget.notes,
          selectedMeal: widget.selectedMeal,
          foodId: widget.foodId, // NEW: Pass foodId to result page
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pct = (_progress * 100).clamp(0, 100).round();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "Processing",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Processing meal entry...",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            const SizedBox(height: 16),
            // LinearProgressIndicator(value: _progress),
            // const SizedBox(height: 8),
            // Progress bar - add color
            LinearProgressIndicator(
              value: _progress,
              color: Color(0xFF2DD4BF),         // teal fill
              backgroundColor: Color(0xFF1E293B), // dark track
            ),
            Text("$pct%", style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}