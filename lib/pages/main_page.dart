import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/meal_entry.dart';
import '../models/patient.dart';
import '../models/patient_filter.dart';
import '../pages/edit_meal_entry.dart';
import '../services/patient_repository.dart';
import '../sheets/meal_action_sheet.dart';
import '../sheets/patient_filter_sheet.dart';
import '../theme/app_colors.dart';
import '../widgets/app_drawer.dart';
import '../widgets/patient_checklist_card.dart';
import '../widgets/patient_search_bar.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  DateTime selectedDay = dateOnly(DateTime.now());

  // TODO: replace with real logged-in nurse id later (Supabase auth mapping)
  final int _currentNurseId = 1;

  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  List<Patient> _allPatients = [];
  bool _isLoading = true;
  int _refreshKey = 0;

  PatientFilter _filter = const PatientFilter();

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() => _isLoading = true);

    final patients = await PatientRepository.fetchPatients();

    if (!mounted) return;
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

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<PatientFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) => PatientFilterSheet(
        initial: _filter,
        patients: _allPatients,
      ),
    );

    if (result != null && mounted) {
      setState(() => _filter = result);
    }
  }

  String _roomNoFromPatient(Patient p) {
    final raw = p.roomDisplay.trim();
    final match = RegExp(r'([A-Z])(\d{2})-(\d{2})-(\d{2})').firstMatch(raw);
    return match?.group(3) ?? '';
  }

  List<Patient> _filteredPatients() {
    final q = _query.trim().toLowerCase();

    return _allPatients.where((p) {
      final name = p.name.toLowerCase();
      final roomStr = p.roomDisplay.toLowerCase();

      final matchesSearch =
          q.isEmpty || name.contains(q) || roomStr.contains(q);

      if (_filter.blocks.isEmpty) {
        return matchesSearch;
      }

      final block = p.block.trim();
      final level = p.floor.trim();
      final roomNo = _roomNoFromPatient(p);

      if (!_filter.blocks.contains(block)) return false;

      if (_filter.levels.isNotEmpty && !_filter.levels.contains(level)) {
        return false;
      }

      if (_filter.rooms.isNotEmpty && !_filter.rooms.contains(roomNo)) {
        return false;
      }

      return matchesSearch;
    }).toList();
  }

  void _openDayPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2DD4BF),
                  ),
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

  void _showInfo() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          'About / Help',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'MealTracker Prototype\n\n'
          '• Track patient meals\n'
          '• Change dates\n'
          '• Connected to Supabase!',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: Color(0xFF2DD4BF)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndClearAllMealEntries() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text(
          'Clear all meal entries?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will permanently delete all meal entries.\n\n'
          'This action cannot be undone.',
          style: TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await PatientRepository.clearAllMealEntries();

      if (!mounted) return;
      setState(() => _refreshKey++);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All meal entries cleared.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to clear entries: $e')),
      );
    }
  }

  Future<void> _openMealSheet(Patient p, MealType meal) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) => MealActionSheet(
        patient: p,
        day: selectedDay,
        mealType: meal,
        currentNurseId: _currentNurseId,
        onEditEntry: (mealEntryId) async {
          final saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => EditMealEntryPage(
                mealEntryId: mealEntryId,
                currentNurseId: _currentNurseId,
              ),
            ),
          );
          return saved == true;
        },
      ),
    );

    if (changed == true && mounted) {
      setState(() => _refreshKey++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = _filteredPatients();

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: AppDrawer(onShowInfo: _showInfo),
      appBar: AppBar(
        backgroundColor: AppColors.paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "MealTracker",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _confirmAndClearAllMealEntries,
            tooltip: 'Clear all meal entries',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPatients,
            tooltip: 'Refresh patients',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SummaryHeader(day: selectedDay, onTapDate: _openDayPicker),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: PatientSearchBar(
                        controller: _searchCtrl,
                        hintText: "Search patient (name / room)",
                        onChanged: (v) => setState(() => _query = v),
                        onClear: () => setState(() {
                          _searchCtrl.clear();
                          _query = '';
                        }),
                      ),
                    ),
                    IconButton(
                      onPressed: _openFilterSheet,
                      tooltip: 'Filters',
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.filter_list, color: Colors.white),
                          if (_filter.isActive)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  "Patients (${patients.length})",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                if (patients.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Center(
                      child: Text(
                        "No patients found.",
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  )
                else
                  ...patients.map(
                    (p) => PatientChecklistCard(
                      key: ValueKey('${p.id}-$_refreshKey'),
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
        color: const Color(0xFF475569),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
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
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _fmt(day),
                      style: const TextStyle(color: Color(0xFFCBD5E1)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_today_outlined,
              color: Color(0xFFCBD5E1),
            ),
            onPressed: onTapDate,
            tooltip: "Change date",
          ),
        ],
      ),
    );
  }
}