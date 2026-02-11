class Patient {
  final String id;
  final String name;
  final String room;

  const Patient({required this.id, required this.name, required this.room});

  // NEW: Create Patient from Supabase data
  factory Patient.fromSupabase(Map<String, dynamic> json) {
    final block = json['block'] as String;
    final floor = json['floor'] as String;
    final room = json['room'] as String;
    final bed = json['bed'] as String;
    
    return Patient(
      id: json['patient_id'].toString(),
      name: json['name'] as String,
      room: 'Blk $block$floor-$room-$bed',
    );
  }
}

// Keep mock patients for backup/testing
const mockPatients = <Patient>[
  Patient(id: "p1", name: "John Doe", room: "301"),
  Patient(id: "p2", name: "Mary Smith", room: "205"),
  Patient(id: "p3", name: "Robert Johnson", room: "412"),
  Patient(id: "p4", name: "Lisa Williams", room: "308"),
  Patient(id: "p5", name: "James Brown", room: "156"),
];