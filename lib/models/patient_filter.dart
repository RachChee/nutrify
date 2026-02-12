class PatientFilter {
  final List<String> blocks; // e.g. ["A", "B"]
  final List<String> levels; // e.g. ["02", "03"]
  final List<String> rooms;  // e.g. ["01", "02"]

  const PatientFilter({
    this.blocks = const [],
    this.levels = const [],
    this.rooms = const [],
  });

  // Active once block is chosen (since everything depends on it)
  bool get isActive => blocks.isNotEmpty;

  PatientFilter copyWith({
    List<String>? blocks,
    List<String>? levels,
    List<String>? rooms,
  }) {
    return PatientFilter(
      blocks: blocks ?? this.blocks,
      levels: levels ?? this.levels,
      rooms: rooms ?? this.rooms,
    );
  }

  PatientFilter cleared() => const PatientFilter();
}
