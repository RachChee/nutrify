import 'package:flutter/material.dart';
import '../store/entry_store.dart';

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
