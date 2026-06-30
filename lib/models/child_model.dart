class Child {
  int? id;
  String name;
  String dob;
  String gender;
  DateTime createdAt;

  Child({
    this.id,
    required this.name,
    required this.dob,
    required this.gender,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dob': dob,
      'gender': gender,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Child.fromMap(Map<String, dynamic> map) {
    return Child(
      id: map['id'],
      name: map['name'],
      dob: map['dob'],
      gender: map['gender'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  int getAge() {
    final birthDate = DateTime.parse(dob);
    final today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }
}