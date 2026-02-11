class PatientSupabase {
  final int id;
  final String name;
  final String block;
  final String floor;
  final String room;
  final String bed;

  PatientSupabase({
    required this.id,
    required this.name,
    required this.block,
    required this.floor,
    required this.room,
    required this.bed,
  });

  // Get full room display: "Blk D3-01-01"
  String get fullRoom => 'Blk $block$floor-$room-$bed';

  // Convert to your existing Patient model format (for compatibility)
  String get oldRoomFormat => fullRoom; // or just use fullRoom

  // Create from Supabase JSON
  factory PatientSupabase.fromJson(Map<String, dynamic> json) {
    return PatientSupabase(
      id: json['patient_id'] as int,
      name: json['name'] as String,
      block: json['block'] as String,
      floor: json['floor'] as String,
      room: json['room'] as String,
      bed: json['bed'] as String,
    );
  }

  // Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'block': block,
      'floor': floor,
      'room': room,
      'bed': bed,
    };
  }

  // Convert to your old Patient model (for gradual migration)
  // We'll use this to avoid breaking existing UI code
  Map<String, String> toOldPatientFormat() {
    return {
      'id': id.toString(),
      'name': name,
      'room': fullRoom,
    };
  }
}