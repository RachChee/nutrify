import 'package:flutter/material.dart';

class FilterSheetActions extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onApply;

  const FilterSheetActions({
    super.key,
    required this.onClear,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onClear,
              child: const Text('Clear'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: onApply,
              child: const Text('Apply'),
            ),
          ),
        ],
      ),
    );
  }
}
