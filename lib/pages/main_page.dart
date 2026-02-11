import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../sheets/meal_action_sheet.dart';
import '../theme/app_colors.dart';
import '../widgets/patient_checklist_card.dart';
import '../store/entry_store.dart';
import '../widgets/app_drawer.dart';
import '../widgets/patient_search_bar.dart';
import '../services/patient_repository.dart'; // NEW IMPORT

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  DateTime selectedDay = dateOnly(DateTime.now());

  // Search state
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  // NEW: State for Supabase data
  List<Patient> _allPatients = [];
  bool _isLoading = true;
  int _refreshKey = 0; // NEW: Force rebuild of patient cards

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  // NEW: Load patients from Supabase
  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);
    
    final patients = await PatientRepository.fetchPatients();
    
    setState(() {
      _allPatients = patients;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // UPDATED: Filter from loaded patients
  List<Patient> _filteredPatients() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _allPatients;

    return _allPatients.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.room.toLowerCase().contains(q);
    }).toList();
  }

  // =========================
  // Date Picker
  // =========================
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
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: selectedDay,
                onDateTimeChanged: (d) {
                  setState(() => selectedDay = dateOnly(d));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // About / Help dialog
  // =========================
  void _showInfo() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('About / Help'),
        content: const Text(
          'MealTracker Prototype\n\n'
          '• Track patient meals\n'
          '• Change dates\n'
          '• Connected to Supabase!', // UPDATED
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // =========================
  // Meal Action Sheet
  // =========================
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
      // Increment key to force patient cards to rebuild
      setState(() => _refreshKey++);
    }
  }

  // =========================
  // Clear all entries
  // =========================
  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear all entries?'),
        content: const Text('This clears the prototype in-memory store.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (ok == true) {
      setState(() => EntryStore.instance.clear());
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final patients = _filteredPatients();

    return Scaffold(
      backgroundColor: AppColors.bg,

      // LEFT-sliding hamburger drawer
      drawer: AppDrawer(
        onShowInfo: _showInfo,
      ),

      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "MealTracker",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),

        // Hamburger icon
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),

        actions: [
          // NEW: Refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPatients,
            tooltip: 'Refresh patients',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmClear,
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator()) // NEW: Loading state
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryHeader(
                  day: selectedDay,
                  onTapDate: _openDayPicker,
                ),
                const SizedBox(height: 14),

                // ✅ Search bar widget (separate file)
                PatientSearchBar(
                  controller: _searchCtrl,
                  hintText: "Search patient (name / room)",
                  onChanged: (v) => setState(() => _query = v),
                  onClear: () => setState(() {
                    _searchCtrl.clear();
                    _query = '';
                  }),
                ),

                const SizedBox(height: 14),

                Text(
                  "Patients (${patients.length})",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF374151),
                  ),
                ),
                const SizedBox(height: 10),

                if (patients.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text(
                        "No patients found.",
                        style: TextStyle(color: Color(0xFF6B7280)),
                      ),
                    ),
                  )
                else
                  ...patients.map(
                    (p) => PatientChecklistCard(
                      key: ValueKey('${p.id}-$_refreshKey'), // Force rebuild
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

// =========================
// Summary Header Widget
// =========================
class _SummaryHeader extends StatelessWidget {
  final DateTime day;
  final VoidCallback onTapDate;

  const _SummaryHeader({
    required this.day,
    required this.onTapDate,
  });

  String _fmt(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 6),
          )
        ],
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
                    const Text(
                      "Today",
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _fmt(day),
                      style: const TextStyle(color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_today_outlined,
              color: Color(0xFF6B7280),
            ),
            onPressed: onTapDate,
            tooltip: "Change date",
          ),
        ],
      ),
    );
  }
}