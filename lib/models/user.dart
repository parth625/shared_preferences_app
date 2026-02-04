class Student {
  final int rollNo;
  final String firstName;
  final String lastName;
  final String studentClass;
  final String state;
  final List<String> cities;

  Student({
    required this.rollNo,
    required this.firstName,
    required this.lastName,
    required this.studentClass,
    required this.state,
    required this.cities,
  });

  Student copyWith({
    String? firstName,
    String? lastName,
    String? studentClass,
    String? state,
    List<String>? cities,
  }) {
    return Student(
      rollNo: rollNo,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      studentClass: studentClass ?? this.studentClass,
      state: state ?? this.state,
      cities: cities ?? this.cities,
    );
  }

  Map<String, dynamic> toJson() => {
    'rollNo': rollNo,
    'firstName': firstName,
    'lastName': lastName,
    'state': state,
    'studentClass': studentClass,
    'cities': cities,
  };

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      rollNo: json['rollNo'],
      firstName: json['firstName'],
      lastName: json['lastName'],

      state: json['state'],
      studentClass: json['studentClass'],
      cities: List<String>.from(json['cities']),
    );
  }
}
