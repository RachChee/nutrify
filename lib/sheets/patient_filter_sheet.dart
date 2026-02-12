import 'package:flutter/material.dart';

import '../models/patient.dart';
import '../models/patient_filter.dart';
import '../widgets/row_filter.dart';
import '../widgets/filter_sheet_actions.dart';

class PatientFilterSheet extends StatefulWidget {
  final PatientFilter initial;
  final List<Patient> patients;

  const PatientFilterSheet({
    super.key,
    required this.initial,
    required this.patients,
  });

  @override
  State<PatientFilterSheet> createState() => _PatientFilterSheetState();
}

class _PatientFilterSheetState extends State<PatientFilterSheet> {
  late List<String> _blocksSelected;
  late List<String> _levelsSelected;
  late List<String> _roomsSelected;

  @override
  void initState() {
    super.initState();
    _blocksSelected = [...widget.initial.blocks];
    _levelsSelected = [...widget.initial.levels];
    _roomsSelected = [...widget.initial.rooms];

    _enforceDependencies();
  }

  // ✅ Uses structured Patient fields (no regex, no Patient.room string)
  // block = p.block, level = p.floor, room = p.roomNo
  List<(String block, String level, String room)> _allTriples() {
    final triples = <(String, String, String)>[];

    for (final p in widget.patients) {
      final block = p.block.trim();
      final level = p.floor.trim();
      final room = p.roomNo.trim();

      if (block.isEmpty || level.isEmpty) continue;
      triples.add((block, level, room)); // room can be empty; we handle later
    }

    return triples;
  }

  List<String> _availableBlocks() {
    final set = _allTriples()
        .map((t) => t.$1)
        .where((b) => b.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return set;
  }

  List<String> _availableLevels() {
    final triples = _allTriples();
    final set = triples
        .where((t) => _blocksSelected.contains(t.$1))
        .map((t) => t.$2)
        .where((l) => l.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return set;
  }

  List<String> _availableRooms() {
    final triples = _allTriples();
    final set = triples
        .where((t) => _blocksSelected.contains(t.$1))
        .where((t) => _levelsSelected.contains(t.$2))
        .map((t) => t.$3)
        .where((r) => r.isNotEmpty) // only real room numbers
        .toSet()
        .toList()
      ..sort();
    return set;
  }

  void _enforceDependencies() {
    // Rule 1: No block → no level/room
    if (_blocksSelected.isEmpty) {
      _levelsSelected.clear();
      _roomsSelected.clear();
      return;
    }

    // Keep only levels that exist under the selected blocks
    final validLevels = _availableLevels().toSet();
    _levelsSelected = _levelsSelected.where(validLevels.contains).toList();

    // Rule 2: No level → no room
    if (_levelsSelected.isEmpty) {
      _roomsSelected.clear();
      return;
    }

    // Keep only rooms that exist under selected blocks+levels
    final validRooms = _availableRooms().toSet();
    _roomsSelected = _roomsSelected.where(validRooms.contains).toList();
  }

  void _toggle(List<String> list, String v) {
    setState(() {
      if (list.contains(v)) {
        list.remove(v);
      } else {
        list.add(v);
        list.sort();
      }
      _enforceDependencies();
    });
  }

  Widget _chips({
    required List<String> options,
    required List<String> selected,
    required void Function(String v) onTap,
    required bool enabled,
    required String disabledText,
    String Function(String v)? labelBuilder,
  }) {
    if (!enabled) {
      return Text(
        disabledText,
        style: const TextStyle(color: Color(0xFF6B7280)),
      );
    }

    if (options.isEmpty) {
      return const Text(
        'No options',
        style: TextStyle(color: Color(0xFF6B7280)),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((v) {
        final isOn = selected.contains(v);
        final label = labelBuilder == null ? v : labelBuilder(v);

        return ChoiceChip(
          label: Text(label),
          selected: isOn,
          onSelected: (_) => onTap(v),
        );
      }).toList(),
    );
  }

  void _clear() {
    setState(() {
      _blocksSelected.clear();
      _levelsSelected.clear();
      _roomsSelected.clear();
    });
  }

  void _apply() {
    // enforce again on apply (extra safety)
    final blocks = [..._blocksSelected];
    final levels = blocks.isEmpty ? <String>[] : [..._levelsSelected];
    final rooms =
    (blocks.isNotEmpty && levels.isNotEmpty) ? [..._roomsSelected] : <String>[];

    Navigator.pop(
      context,
      PatientFilter(blocks: blocks, levels: levels, rooms: rooms),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _availableBlocks();
    final levels = _blocksSelected.isNotEmpty ? _availableLevels() : <String>[];
    final rooms = (_blocksSelected.isNotEmpty && _levelsSelected.isNotEmpty)
        ? _availableRooms()
        : <String>[];

    final levelEnabled = _blocksSelected.isNotEmpty;
    final roomEnabled = _blocksSelected.isNotEmpty && _levelsSelected.isNotEmpty;

    return Container(
      // ✅ Fixes the “gap” at the bottom by adding safe-area padding INSIDE
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header row
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filter patients',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),

          // Block
          FilterRow(
            label: 'Block',
            child: _chips(
              options: blocks,
              selected: _blocksSelected,
              onTap: (v) => _toggle(_blocksSelected, v),
              enabled: true,
              disabledText: '',
            ),
          ),

          // Level (label always shown; chips only shown after Block selected)
          // ✅ OPTION 1: Hide Level completely until Block is selected
          if (_blocksSelected.isNotEmpty)
            FilterRow(
              label: 'Level',
              child: _chips(
                options: levels,
                selected: _levelsSelected,
                onTap: (v) => _toggle(_levelsSelected, v),
                enabled: true,
                disabledText: '',
                labelBuilder: (v) => 'L$v',
              ),
            ),

// ✅ OPTION 1: Hide Room completely until Block + Level are selected
          if (_blocksSelected.isNotEmpty && _levelsSelected.isNotEmpty)
            FilterRow(
              label: 'Room',
              child: _chips(
                options: rooms,
                selected: _roomsSelected,
                onTap: (v) => _toggle(_roomsSelected, v),
                enabled: true,
                disabledText: '',
                labelBuilder: (v) => 'R$v',
              ),
            ),



          // Bottom actions (Clear / Apply)
          FilterSheetActions(
            onClear: _clear,
            onApply: _apply,
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
