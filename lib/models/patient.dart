class Patient {
  final String id;
  final String name;
  final String room;

  const Patient({required this.id, required this.name, required this.room});
}

const mockPatients = <Patient>[
  Patient(id: "p1", name: "John Doe", room: "301"),
  Patient(id: "p2", name: "Mary Smith", room: "205"),
  Patient(id: "p3", name: "Robert Johnson", room: "412"),
  Patient(id: "p4", name: "Lisa Williams", room: "308"),
  Patient(id: "p5", name: "James Brown", room: "156"),
];
