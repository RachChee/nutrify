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

  List<(String block, String level, String room)> _allTriples() {
    final triples = <(String, String, String)>[];

    for (final p in widget.patients) {
      final block = p.block.trim();
      final level = p.floor.trim();
      final room = p.roomNo.trim();

      if (block.isEmpty || level.isEmpty) continue;
      triples.add((block, level, room));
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
        .where((r) => r.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return set;
  }

  void _enforceDependencies() {
    if (_blocksSelected.isEmpty) {
      _levelsSelected.clear();
      _roomsSelected.clear();
      return;
    }

    final validLevels = _availableLevels().toSet();
    _levelsSelected = _levelsSelected.where(validLevels.contains).toList();

    if (_levelsSelected.isEmpty) {
      _roomsSelected.clear();
      return;
    }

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
        style: const TextStyle(color: Color(0xFFCBD5E1)),
      );
    }

    if (options.isEmpty) {
      return const Text(
        'No options',
        style: TextStyle(color: Color(0xFFCBD5E1)),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((v) {
        final isOn = selected.contains(v);
        final label = labelBuilder == null ? v : labelBuilder(v);

        return ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              color: isOn ? Colors.black : Colors.white,
              fontWeight: isOn ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
          selected: isOn,
          selectedColor: const Color(0xFF2DD4BF),
          backgroundColor: const Color(0xFF1E293B),
          side: BorderSide(
            color: isOn ? const Color(0xFF2DD4BF) : const Color(0xFF64748B),
          ),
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
    final blocks = [..._blocksSelected];
    final levels = blocks.isEmpty ? <String>[] : [..._levelsSelected];
    final rooms = (blocks.isNotEmpty && levels.isNotEmpty)
        ? [..._roomsSelected]
        : <String>[];

    Navigator.pop(
      context,
      PatientFilter(blocks: blocks, levels: levels, rooms: rooms),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _availableBlocks();
    final levels =
        _blocksSelected.isNotEmpty ? _availableLevels() : <String>[];
    final rooms =
        (_blocksSelected.isNotEmpty && _levelsSelected.isNotEmpty)
            ? _availableRooms()
            : <String>[];

    final levelEnabled = _blocksSelected.isNotEmpty;
    final roomEnabled =
        _blocksSelected.isNotEmpty && _levelsSelected.isNotEmpty;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF475569),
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
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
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