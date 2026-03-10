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
    final isComplete = progress == MealProgress.complete;

    final IconData icon =
        isComplete ? Icons.check_circle : Icons.schedule;
    final Color iconColor =
        isComplete ? Colors.black : Colors.orange.shade400;
    final Color bgColor =
        isComplete ? const Color(0xFF2DD4BF) : const Color(0xFF1E293B);
    final Color borderColor =
        isComplete ? const Color(0xFF2DD4BF) : const Color(0xFF334155);
    final Color textColor =
        isComplete ? Colors.black : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(
              letter,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}