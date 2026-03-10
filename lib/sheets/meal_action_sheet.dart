// lib/sheets/meal_action_sheet.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../theme/app_colors.dart';
import '../pages/create_after_meal_entry_page.dart';
import '../pages/edit_meal_entry.dart';

class MealActionSheet extends StatefulWidget {
  final Patient patient;
  final DateTime day;
  final MealType mealType;
  final int currentNurseId;

  final Future<bool> Function(int mealEntryId)? onEditEntry;

  const MealActionSheet({
    super.key,
    required this.patient,
    required this.day,
    required this.mealType,
    required this.currentNurseId,
    this.onEditEntry,
  });

  @override
  State<MealActionSheet> createState() => _MealActionSheetState();
}

class _MealActionSheetState extends State<MealActionSheet> {
  bool _loading = true;
  int? _mealEntryId;
  String? _error;

  String _dbDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  // ✅ FIXED: use dbValue which is now capitalised to match DB
  String _dbMealType(MealType t) => t.dbValue;

  @override
  void initState() {
    super.initState();
    _loadExistingEntry();
  }

  Future<void> _loadExistingEntry() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final pid = int.tryParse(widget.patient.id);

      final row = await Supabase.instance.client
          .from('meal_entry')
          .select('meal_entry_id')
          .eq('patient_id', pid ?? widget.patient.id)
          .eq('meal_date', _dbDate(widget.day))
          .eq('meal_type', _dbMealType(widget.mealType))
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        _mealEntryId = row?['meal_entry_id'] as int?;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _handlePrimaryAction() async {
    if (_loading) return;

    // EDIT
    if (_mealEntryId != null) {
      bool saved = false;

      if (widget.onEditEntry != null) {
        saved = await widget.onEditEntry!(_mealEntryId!);
      } else {
        saved = (await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => EditMealEntryPage(
                  mealEntryId: _mealEntryId!,
                  currentNurseId: widget.currentNurseId,
                ),
              ),
            )) ==
            true;
      }

      if (saved && mounted) Navigator.pop(context, true);
      return;
    }

    // CREATE
    final saved = (await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => CreateAfterMealEntryPage(
              patient: widget.patient,
              day: widget.day,
              mealType: widget.mealType,
            ),
          ),
        )) ==
        true;

    if (saved && mounted) Navigator.pop(context, true);
  }

  Future<void> _handleDelete() async {
    if (_mealEntryId == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          "Delete entry?",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "This action cannot be undone.",
          style: TextStyle(color: Color(0xFFCBD5E1)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color(0xFFCBD5E1)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await Supabase.instance.client
        .from('meal_entry')
        .delete()
        .eq('meal_entry_id', _mealEntryId!);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final title = "${widget.patient.name} • ${widget.mealType.label}";
    final subtitle = _loading
        ? "Checking entry..."
        : (_error != null)
            ? "Couldn't check entry"
            : (_mealEntryId == null ? "Not logged yet" : "Entry exists");

    final primaryText = _mealEntryId == null ? "Create Entry" : "Edit Entry";

    const sheetBg = Color(0xFF475569);

    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: const BoxDecoration(
          color: sheetBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFFCBD5E1)),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 12),

              // Primary (Edit/Create)
              SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2DD4BF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _loading ? null : _handlePrimaryAction,
                  child: Text(
                    primaryText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              // Delete (only if exists)
              if (_mealEntryId != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _handleDelete,
                    child: const Text(
                      "Delete Entry",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}