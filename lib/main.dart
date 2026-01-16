import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

void main() {
  runApp(const MyApp());
}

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
   MAIN PAGE
======================= */
class MainPage extends StatelessWidget {
  const MainPage({super.key});

  // Your color scheme
  static const bg = Color(0xFFF3F3F3);
  static const paleYellow = Color(0xFFFFE6A7);
  static const lightMint = Color(0xFFBFD8D4);
  static const brown = Color(0xFF7A5A3A);

  @override
  Widget build(BuildContext context) {
    final patients = _mockPatients;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          "MealTracker",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.notifications_none),
          ),
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.menu),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: paleYellow,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateEntryPage()),
          );
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Search
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6)),
              ],
            ),
            child: const TextField(
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "Search patients...",
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Overview card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Overview",
                  style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Expanded(
                      child: _OverviewTile(
                        bg: Color(0xFFE6FFFB),
                        value: "12/15",
                        label: "Meals Logged",
                        valueColor: Color(0xFF0F766E),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _OverviewTile(
                        bg: Color(0xFFFFEDD5),
                        value: "3",
                        label: "Need Attention",
                        valueColor: Color(0xFFC2410C),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Patients header
          Text(
            "Patients (${patients.length})",
            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 10),

          // Patient list cards
          ...patients.map((p) => _PatientCard(
                name: p.name,
                room: p.room,
                avg: p.avg,
                breakfast: p.breakfast,
                lunch: p.lunch,
                dinner: p.dinner,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Tapped ${p.name} (detail page next step)")),
                  );
                },
              )),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/* =======================
   SMALL UI HELPERS (HOME)
======================= */

class _OverviewTile extends StatelessWidget {
  final Color bg;
  final String value;
  final String label;
  final Color valueColor;

  const _OverviewTile({
    required this.bg,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: valueColor),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Color(0xFF4B5563))),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final String name;
  final String room;
  final int avg;
  final _MealStatus breakfast;
  final _MealStatus lunch;
  final _MealStatus dinner;
  final VoidCallback onTap;

  const _PatientCard({
    required this.name,
    required this.room,
    required this.avg,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.onTap,
  });

  Color _avgColor(int avg) {
    if (avg >= 80) return Colors.green.shade700;
    if (avg >= 60) return Colors.orange.shade700;
    return Colors.red.shade700;
  }

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(RegExp(r"\s+"))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDBEAFE),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF374151)),
                  ),
                ),
                const SizedBox(width: 12),

                // Name + room
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                      const SizedBox(height: 2),
                      Text("Room $room", style: const TextStyle(color: Color(0xFF6B7280))),
                    ],
                  ),
                ),

                const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _MealBadge(letter: "B", status: breakfast),
                const SizedBox(width: 8),
                _MealBadge(letter: "L", status: lunch),
                const SizedBox(width: 8),
                _MealBadge(letter: "D", status: dinner),
                const Spacer(),
                const Text("Avg: ", style: TextStyle(color: Color(0xFF4B5563))),
                Text(
                  "$avg%",
                  style: TextStyle(fontWeight: FontWeight.w900, color: _avgColor(avg)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

enum _MealStatus { done, pending, attention }

class _MealBadge extends StatelessWidget {
  final String letter;
  final _MealStatus status;

  const _MealBadge({required this.letter, required this.status});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color iconColor;

    switch (status) {
      case _MealStatus.done:
        icon = Icons.check_circle;
        iconColor = Colors.green.shade700;
        break;
      case _MealStatus.pending:
        icon = Icons.schedule;
        iconColor = Colors.orange.shade700;
        break;
      case _MealStatus.attention:
        icon = Icons.error;
        iconColor = Colors.red.shade700;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            letter,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/* =======================
   TEMPORARY MOCK PATIENTS
======================= */

class _PatientMock {
  final String name;
  final String room;
  final int avg;
  final _MealStatus breakfast;
  final _MealStatus lunch;
  final _MealStatus dinner;

  const _PatientMock({
    required this.name,
    required this.room,
    required this.avg,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
  });
}

const _mockPatients = <_PatientMock>[
  _PatientMock(
    name: "John Doe",
    room: "301",
    avg: 75,
    breakfast: _MealStatus.done,
    lunch: _MealStatus.done,
    dinner: _MealStatus.pending,
  ),
  _PatientMock(
    name: "Mary Smith",
    room: "205",
    avg: 85,
    breakfast: _MealStatus.done,
    lunch: _MealStatus.done,
    dinner: _MealStatus.done,
  ),
  _PatientMock(
    name: "Robert Johnson",
    room: "412",
    avg: 65,
    breakfast: _MealStatus.done,
    lunch: _MealStatus.pending,
    dinner: _MealStatus.pending,
  ),
  _PatientMock(
    name: "Lisa Williams",
    room: "308",
    avg: 90,
    breakfast: _MealStatus.done,
    lunch: _MealStatus.done,
    dinner: _MealStatus.done,
  ),
  _PatientMock(
    name: "James Brown",
    room: "156",
    avg: 55,
    breakfast: _MealStatus.pending,
    lunch: _MealStatus.pending,
    dinner: _MealStatus.pending,
  ),
];

/* =======================
   CREATE ENTRY PAGE
======================= */

class CreateEntryPage extends StatefulWidget {
  const CreateEntryPage({super.key});

  @override
  State<CreateEntryPage> createState() => _CreateEntryPageState();
}

class _CreateEntryPageState extends State<CreateEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();

  DateTime selectedDate = DateTime.now();

  final List<String> mealOptions = const [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];
  String selectedMeal = 'Breakfast';

  String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  void _openDatePicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Container(
          height: 300,
          color: Colors.white,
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
                  initialDateTime: selectedDate,
                  onDateTimeChanged: (DateTime newDate) {
                    setState(() {
                      selectedDate = newDate;
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onDonePressed() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const EntrySuccessPage(),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bg = MainPage.bg;
    const paleYellow = MainPage.paleYellow;
    const lightMint = MainPage.lightMint;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: paleYellow,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Entry',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: _onDonePressed,
            child: const Text(
              'DONE',
              style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _SectionCard(
                title: "Date",
                child: GestureDetector(
                  onTap: _openDatePicker,
                  child: AbsorbPointer(
                    child: TextField(
                      readOnly: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF3F4F6),
                        hintText: _formatDate(selectedDate),
                        suffixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              _SectionCard(
                title: "Title *",
                child: TextFormField(
                  controller: _titleController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    hintText: 'Enter title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _onDonePressed(),
                ),
              ),

              const SizedBox(height: 12),

              _SectionCard(
                title: "Meal of the day",
                child: DropdownButtonFormField<String>(
                  value: selectedMeal,
                  items: mealOptions
                      .map(
                        (meal) => DropdownMenuItem<String>(
                          value: meal,
                          child: Text(meal),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedMeal = value);
                  },
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF3F4F6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down),
                ),
              ),

              const SizedBox(height: 12),

              _SectionCard(
                title: "Photo",
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 44,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: lightMint,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _onDonePressed,
                  child: const Text(
                    "Save Entry",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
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

/* =======================
   SECTION CARD WIDGET
======================= */

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/* =======================
   SUCCESS PAGE
======================= */

class EntrySuccessPage extends StatelessWidget {
  const EntrySuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    const background = MainPage.bg;
    const brown = MainPage.brown;
    const lightMint = MainPage.lightMint;
    const paleYellow = MainPage.paleYellow;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            // Top-right close "X"
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: brown, size: 30),
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const MainPage()),
                    (route) => false,
                  );
                },
              ),
            ),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Check icon in pale yellow circle
                  Container(
                    width: 86,
                    height: 86,
                    decoration: const BoxDecoration(
                      color: paleYellow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 46,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    "You’re all set!",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: brown,
                    ),
                  ),

                  const SizedBox(height: 26),

                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: lightMint,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CreateEntryPage(),
                          ),
                        );
                      },
                      child: const Text(
                        'Log After Meal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
