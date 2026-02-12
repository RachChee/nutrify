class Patient {
  final String id;
  final String name;

  final String block;
  final String floor;
  final String roomNo;
  final String bed;

  const Patient({
    required this.id,
    required this.name,
    required this.block,
    required this.floor,
    required this.roomNo,
    required this.bed,
  });

  // 🔵 Display string derived from real data
  String get roomDisplay => 'Blk $block$floor-$roomNo-$bed';

  factory Patient.fromSupabase(Map<String, dynamic> json) {
    return Patient(
      id: json['patient_id'].toString(),
      name: json['name'] ?? '',
      block: json['block'] ?? '',
      floor: json['floor'] ?? '',
      roomNo: json['room'] ?? '',
      bed: json['bed'] ?? '',
    );
  }
}
