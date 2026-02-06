class Student {
  final int rollNo;
  final String firstName;
  final String lastName;
  final String studentClass;
  final String state;
  final List<String> cities;
  bool isFavourite;

  Student({
    required this.rollNo,
    required this.firstName,
    required this.lastName,
    required this.studentClass,
    required this.state,
    required this.cities,
    this.isFavourite = false,
  });

  Student copyWith({
    String? firstName,
    String? lastName,
    String? studentClass,
    String? state,
    List<String>? cities,
    bool? isFavourite,
  }) {
    return Student(
      rollNo: rollNo,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      studentClass: studentClass ?? this.studentClass,
      state: state ?? this.state,
      cities: cities ?? this.cities,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  Map<String, dynamic> toJson() => {
    'rollNo': rollNo,
    'firstName': firstName,
    'lastName': lastName,
    'state': state,
    'studentClass': studentClass,
    'cities': cities,
    'isFavourite': isFavourite,
  };

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      rollNo: json['rollNo'],
      firstName: json['firstName'],
      lastName: json['lastName'],

      state: json['state'],
      studentClass: json['studentClass'],
      cities: List<String>.from(json['cities']),
      isFavourite: json['isFavourite'],
    );
  }
}
