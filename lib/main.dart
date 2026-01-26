import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

void main() => runApp(const MyApp());

/* =======================
   APP
======================= */

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainPage(),
    );
  }
}

/* =======================
   THEME
======================= */

class AppColors {
  static const bg = Color(0xFFF3F3F3);
  static const paleYellow = Color(0xFFFFE6A7);
  static const lightMint = Color(0xFFBFD8D4);
  static const brown = Color(0xFF7A5A3A);
}

/* =======================
   MODELS
======================= */

class Patient {
  final String id;
  final String name;
  final String room;

  const Patient({required this.id, required this.name, required this.room});
}

enum MealType { breakfast, lunch, dinner }

extension MealTypeX on MealType {
  String get short => switch (this) {
        MealType.breakfast => 'B',
        MealType.lunch => 'L',
        MealType.dinner => 'D',
      };

  String get label => switch (this) {
        MealType.breakfast => 'Breakfast',
        MealType.lunch => 'Lunch',
        MealType.dinner => 'Dinner',
      };
}

enum MealPhase { before, after }

extension MealPhaseX on MealPhase {
  String get label => switch (this) {
        MealPhase.before => 'Before meal',
        MealPhase.after => 'After meal',
      };
}

class MealEntry {
  final String patientId;
  final DateTime day; // date-only
  final MealType mealType;
  final MealPhase phase;
  final DateTime createdAt;

  final String notes;
  final int? percentEaten; // only meaningful for AFTER

  const MealEntry({
    required this.patientId,
    required this.day,
    required this.mealType,
    required this.phase,
    required this.createdAt,
    required this.notes,
    required this.percentEaten,
  });

  MealEntry copyWith({
    String? notes,
    int? percentEaten,
  }) {
    return MealEntry(
      patientId: patientId,
      day: day,
      mealType: mealType,
      phase: phase,
      createdAt: createdAt,
      notes: notes ?? this.notes,
      percentEaten: percentEaten ?? this.percentEaten,
    );
  }
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/* =======================
   STORE (IN-MEMORY PROTOTYPE)
======================= */

class EntryStore {
  EntryStore._();
  static final EntryStore instance = EntryStore._();

  final Map<String, MealEntry> _byKey = {};

  String _key(String patientId, DateTime day, MealType meal, MealPhase phase) {
    final dd = dateOnly(day);
    return '$patientId-${dd.year}-${dd.month}-${dd.day}-${meal.name}-${phase.name}';
  }

  MealEntry? get(String patientId, DateTime day, MealType meal, MealPhase phase) {
    return _byKey[_key(patientId, day, meal, phase)];
  }

  void upsert(MealEntry entry) {
    _byKey[_key(entry.patientId, entry.day, entry.mealType, entry.phase)] = entry;
  }

  void remove(String patientId, DateTime day, MealType meal, MealPhase phase) {
    _byKey.remove(_key(patientId, day, meal, phase));
  }

  void clear() => _byKey.clear();
}

/* =======================
   MOCK PATIENTS
======================= */

const mockPatients = <Patient>[
  Patient(id: "p1", name: "John Doe", room: "301"),
  Patient(id: "p2", name: "Mary Smith", room: "205"),
  Patient(id: "p3", name: "Robert Johnson", room: "412"),
  Patient(id: "p4", name: "Lisa Williams", room: "308"),
  Patient(id: "p5", name: "James Brown", room: "156"),
];

/* =======================
   PROGRESS (YOUR 3 STATES)
======================= */

enum MealProgress { none, beforeOnly, complete }

MealProgress mealProgressFor({
  required String patientId,
  required DateTime day,
  required MealType meal,
}) {
  final before = EntryStore.instance.get(patientId, day, meal, MealPhase.before);
  final after = EntryStore.instance.get(patientId, day, meal, MealPhase.after);

  if (before == null && after == null) return MealProgress.none;
  if (before != null && after == null) return MealProgress.beforeOnly;
  return MealProgress.complete;
}

/* =======================
   MAIN PAGE (CHECKLIST)
======================= */

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  DateTime selectedDay = dateOnly(DateTime.now());

  void _openDayPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SizedBox(
        height: 320,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: selectedDay,
                onDateTimeChanged: (d) => setState(() => selectedDay = dateOnly(d)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMealSheet(Patient p, MealType meal) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MealActionSheet(
        patient: p,
        day: selectedDay,
        mealType: meal,
      ),
    );

    if (changed == true) {
      setState(() {});
    }
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear all entries?'),
        content: const Text('This clears the prototype in-memory store.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => EntryStore.instance.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text("MealTracker", style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(icon: const Icon(Icons.calendar_today_outlined), onPressed: _openDayPicker),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: _confirmClear),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryHeader(day: selectedDay, onTapDate: _openDayPicker),
          const SizedBox(height: 14),
          Text(
            "Patients (${mockPatients.length})",
            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 10),
          ...mockPatients.map(
            (p) => PatientChecklistCard(
              patient: p,
              day: selectedDay,
              onTapMeal: (meal) => _openMealSheet(p, meal),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final DateTime day;
  final VoidCallback onTapDate;

  const _SummaryHeader({required this.day, required this.onTapDate});

  String _fmt(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTapDate,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                    const SizedBox(height: 4),
                    Text(_fmt(day), style: const TextStyle(color: Color(0xFF6B7280))),
                  ],
                ),
              ),
            ),
          ),
          const Icon(Icons.info_outline, color: Color(0xFF6B7280)),
        ],
      ),
    );
  }
}

/* =======================
   PATIENT CARD + BADGES
======================= */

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
    final progresses = MealType.values
        .map((m) => mealProgressFor(patientId: patient.id, day: day, meal: m))
        .toList();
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
                    Text(patient.name,
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF111827))),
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

class MealBadge extends StatelessWidget {
  final String letter;
  final MealProgress progress;
  final VoidCallback onTap;

  const MealBadge({
    super.key,
    required this.letter,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color iconColor;

    switch (progress) {
      case MealProgress.none:
        icon = Icons.schedule;
        iconColor = Colors.orange.shade700;
        break;
      case MealProgress.beforeOnly:
        icon = Icons.timelapse;
        iconColor = Colors.amber.shade800;
        break;
      case MealProgress.complete:
        icon = Icons.check_circle;
        iconColor = Colors.green.shade700;
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              letter,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF374151)),
            ),
          ],
        ),
      ),
    );
  }
}

/* =======================
   MEAL ACTION SHEET (DYNAMIC UI BY STATUS)
======================= */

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
            Container(width: 44, height: 5, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(4))),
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
                buttonText: "Create Before-meal Entry",
                onPressed: () async {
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

            if (progress == MealProgress.beforeOnly)
              _CTAWithSummary(
                summaryTitle: "Before-meal logged",
                summary: _entrySummary(before!),
                buttonText: "Create After-meal Entry",
                onPressed: () async {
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
    final percent = e.phase == MealPhase.after ? (e.percentEaten ?? 0) : null;
    final note = e.notes.isEmpty ? "No notes" : e.notes;
    return percent == null ? note : "${percent}% eaten • $note";
  }
}

class _CTAOnly extends StatelessWidget {
  final String title;
  final String buttonText;
  final VoidCallback onPressed;

  const _CTAOnly({
    required this.title,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return _SheetCard(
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
              child: const Text("Create Before-meal Entry",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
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
  final String buttonText;
  final VoidCallback onPressed;
  final VoidCallback onEditBefore;

  const _CTAWithSummary({
    required this.summaryTitle,
    required this.summary,
    required this.buttonText,
    required this.onPressed,
    required this.onEditBefore,
  });

  @override
  Widget build(BuildContext context) {
    return _SheetCard(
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
              child: const Text("Create After-meal Entry",
                  style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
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
    return _SheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Both logged", style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),

          _RowSummary(
            title: "Before-meal",
            subtitle: before.notes.isEmpty ? "No notes" : before.notes,
            onEdit: onEditBefore,
          ),
          const SizedBox(height: 8),
          _RowSummary(
            title: "After-meal",
            subtitle: "${after.percentEaten ?? 0}% eaten${after.notes.isEmpty ? "" : " • ${after.notes}"}",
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

class _RowSummary extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onEdit;

  const _RowSummary({
    required this.title,
    required this.subtitle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text("Edit")),
        ],
      ),
    );
  }
}

class _SheetCard extends StatelessWidget {
  final Widget child;

  const _SheetCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: child,
    );
  }
}

/* =======================
   PHASE ENTRY FORM (BEFORE/AFTER)
======================= */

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
            Container(width: 44, height: 5, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(4))),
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
              maxLines: 2,
              decoration: InputDecoration(
                hintText: "Notes (optional)",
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
