// lib/widgets/add_new_button.dart
// bottom right add new button UI

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AddNewButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color? color;
  final double elevation;

  const AddNewButton({
    super.key,
    required this.onPressed,
    this.icon = Icons.add,
    this.color,
    this.elevation = 12,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: color ?? AppColors.brown,
      elevation: elevation,
      onPressed: onPressed,
      child: Icon(
        icon,
        size: 32,
        color: Colors.white,
      ),
    );
  }
}
