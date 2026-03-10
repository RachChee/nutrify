import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_colors.dart';
import '../store/entry_store.dart';
import '../models/meal_entry.dart';
import '../services/image_upload_service.dart';
import '../services/meal_entry_repository.dart';

class AfterMealResultPage extends StatefulWidget {
  final String? imagePath;
  final int percentEaten;

  final String patientId;
  final DateTime day;
  final MealType mealType;

  final String notes;
  final String selectedMeal;
  final int? foodId;
  final int? nurseId;

  const AfterMealResultPage({
    super.key,
    required this.imagePath,
    required this.percentEaten,
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.notes,
    required this.selectedMeal,
    this.foodId,
    this.nurseId,
  });

  @override
  State<AfterMealResultPage> createState() => _AfterMealResultPageState();
}

class _AfterMealResultPageState extends State<AfterMealResultPage> {
  Map<String, dynamic>? _patient;
  String? _foodName;
  String? _nurseName;

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final pid = int.tryParse(widget.patientId);

      final patient = await Supabase.instance.client
          .from('patients')
          .select('patient_id, name, block, floor, room, bed')
          .eq('patient_id', pid ?? widget.patientId)
          .maybeSingle();

      String? foodName;
      if (widget.foodId != null) {
        final food = await Supabase.instance.client
            .from('food_menu')
            .select('food_name')
            .eq('food_id', widget.foodId!)
            .maybeSingle();
        foodName = food?['food_name']?.toString();
      }
      foodName ??=
          widget.selectedMeal.trim().isEmpty ? null : widget.selectedMeal.trim();

      String? nurseName;
      if (widget.nurseId != null) {
        final nurse = await Supabase.instance.client
            .from('nurses')
            .select('name')
            .eq('nurse_id', widget.nurseId!)
            .maybeSingle();
        nurseName = nurse?['name']?.toString();
      }

      setState(() {
        _patient = patient;
        _foodName = foodName;
        _nurseName = nurseName;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _mealTypeLabel(MealType t) {
    switch (t) {
      case MealType.breakfast:
        return "Breakfast";
      case MealType.lunch:
        return "Lunch";
      case MealType.dinner:
        return "Dinner";
    }
  }

  String _prettyDate(DateTime d) => DateFormat("d MMM yyyy").format(d);

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            v,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(0xFF475569),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          blurRadius: 14,
          offset: const Offset(0, 8),
          color: Colors.black.withOpacity(0.2),
        )
      ],
    );
  }

  Widget _patientCard() {
    if (_loading) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text("Loading...", style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_error != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Text(
          "Couldn't load patient info.\n$_error",
          style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
        ),
      );
    }

    final name = (_patient?['name'] ?? 'Unknown').toString();
    final id = (_patient?['patient_id'] ?? widget.patientId).toString();

    final block = _patient?['block']?.toString();
    final floor = _patient?['floor']?.toString();
    final room = _patient?['room']?.toString();
    final bed = _patient?['bed']?.toString();

    final locationBits = <String>[
      if (block != null && block.isNotEmpty) "Block $block",
      if (floor != null && floor.isNotEmpty) "L${floor.padLeft(2, '0')}",
      if (room != null && room.isNotEmpty) "Room ${room.padLeft(2, '0')}",
      if (bed != null && bed.isNotEmpty) "Bed ${bed.padLeft(2, '0')}",
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2DD4BF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  "ID $id",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            locationBits.isEmpty ? "—" : locationBits.join(" • "),
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _afterImageCard() {
    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      final isUrl = widget.imagePath!.startsWith('http');

      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: isUrl
            ? Image.network(
                widget.imagePath!,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 240,
                    color: const Color(0xFF1E293B),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 240,
                    color: const Color(0xFF1E293B),
                    child: const Center(
                      child: Icon(Icons.broken_image,
                          size: 60, color: Color(0xFF64748B)),
                    ),
                  );
                },
              )
            : Image.file(
                File(widget.imagePath!),
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
      );
    }

    return Container(
      height: 240,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF1E293B),
      ),
      child: const Text(
        "No image uploaded",
        style: TextStyle(color: Color(0xFF64748B)),
      ),
    );
  }

  Widget _foodEntryCard() {
    final foodLine = (_foodName == null || _foodName!.trim().isEmpty)
        ? "—"
        : _foodName!.trim();
    final nurseLine = (_nurseName == null || _nurseName!.trim().isEmpty)
        ? "—"
        : _nurseName!.trim();

    final mealLine =
        "${_prettyDate(widget.day)} • ${_mealTypeLabel(widget.mealType)}";

    final barValue = (widget.percentEaten.clamp(0, 100)) / 100.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            foodLine,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            mealLine,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _kv("Logged by", nurseLine),
          _kv("Estimated eaten", "${widget.percentEaten}%"),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: barValue,
              minHeight: 8,
              color: const Color(0xFF2DD4BF),
              backgroundColor: const Color(0xFF1E293B),
            ),
          ),
          if (widget.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              "Notes",
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.notes.trim(),
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _saveAndExit() async {
    setState(() => _saving = true);

    try {
      String? uploadedImageUrl;
      if (widget.imagePath != null &&
          widget.imagePath!.isNotEmpty &&
          !widget.imagePath!.startsWith('http')) {
        uploadedImageUrl = await ImageUploadService.uploadMealImageFromPath(
          widget.imagePath!,
        );
        if (uploadedImageUrl == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text("Image upload failed. Please try again.")),
            );
            setState(() => _saving = false);
          }
          return;
        }
      } else {
        uploadedImageUrl = widget.imagePath;
      }

      final entry = MealEntry(
        patientId: widget.patientId,
        day: dateOnly(widget.day),
        mealType: widget.mealType,
        createdAt: DateTime.now(),
        notes: widget.notes,
        selectedMeal: widget.selectedMeal,
        percentEaten: widget.percentEaten,
        foodId: widget.foodId,
        afterImageUrl: uploadedImageUrl,
      );

      final saved = await MealEntryRepository.upsertMealEntry(entry);

      if (saved == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Failed to save entry. Please try again.")),
          );
          setState(() => _saving = false);
        }
        return;
      }

      EntryStore.instance.upsert(saved);

      if (mounted) {
        Navigator.pop(context, true);
        Navigator.pop(context, true);
      }
    } catch (e) {
      print('Error saving entry: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, false),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2DD4BF),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saving ? null : _saveAndExit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Text(
                        "Done",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            children: [
              _patientCard(),
              const SizedBox(height: 12),
              _afterImageCard(),
              const SizedBox(height: 12),
              _foodEntryCard(),
            ],
          ),
        ),
      ),
    );
  }
}