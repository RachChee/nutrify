import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../store/entry_store.dart';
import '../models/meal_entry.dart';

class AfterMealResultPage extends StatelessWidget {
  final String? imagePath;
  final int percentEaten;

  final String patientId;
  final DateTime day;
  final MealType mealType;

  final String notes;
  final String selectedMeal;
  final int? foodId; // NEW: food_id from database

  const AfterMealResultPage({
    super.key,
    required this.imagePath,
    required this.percentEaten,
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.notes,
    required this.selectedMeal,
    this.foodId, // NEW
  });

  @override
  Widget build(BuildContext context) {
    final barValue = (percentEaten.clamp(0, 100)) / 100.0;

    return WillPopScope(
      // ✅ Android back gesture/button -> CANCEL (go back to Create page, no save)
      onWillPop: () async {
        Navigator.pop(context, false);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.paleYellow,
          foregroundColor: Colors.black,
          elevation: 0,
          title: const Text(
            "Meal Summary",
            style: TextStyle(fontWeight: FontWeight.w800),
          ),

          // ✅ top-left back -> CANCEL (go back to Create page, no save)
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, false),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (imagePath != null && imagePath!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(imagePath!),
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  height: 220,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black12,
                  ),
                  child: const Text("No image uploaded"),
                ),

              const SizedBox(height: 18),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Estimated food eaten",
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 10),

              LinearProgressIndicator(value: barValue),
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "$percentEaten% eaten",
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),

              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("0%"),
                  Text("33%"),
                  Text("66%"),
                  Text("100%"),
                ],
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lightMint,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    // ✅ SAVE ONLY HERE (Done) - NOW WITH FOOD_ID!
                    final entry = MealEntry(
                      patientId: patientId,
                      day: dateOnly(day),
                      mealType: mealType,
                      createdAt: DateTime.now(),
                      notes: notes,
                      selectedMeal: selectedMeal,
                      percentEaten: percentEaten,
                      foodId: foodId, // NEW: Save food_id to database
                      afterImageUrl: imagePath, // Will be URL after image upload is implemented
                    );

                    EntryStore.instance.upsert(entry);

                    // ✅ Done should go back to MAIN page:
                    // Pop this result page (returns true to Create page)
                    Navigator.pop(context, true);

                    // Pop Create page too (returns true to Main page)
                    Navigator.pop(context, true);
                  },
                  child: const Text(
                    "Done",
                    style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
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