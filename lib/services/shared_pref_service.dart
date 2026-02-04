import 'dart:convert';

import 'package:shared_pref_app/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static String key = 'students';

  /// Fetch all student list
  static Future<List<Student>> getStudents() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? jsonString = prefs.getString(key);

    if(jsonString == null) return [];

    List decodedJson = await jsonDecode(jsonString);

    return decodedJson.map((e) => Student.fromJson(e)).toList();
  }

  static Future<void> saveAll(List<Student> students) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      key,
      jsonEncode(students.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> addStudent(Student student)async{
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<Student> students = await getStudents();

    students.add(student);

    await saveAll(students);
  }

  static Future<void> deleteStudent(int rollNo) async{
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<Student> students = await getStudents();

    students.removeWhere((e) => e.rollNo == rollNo);

    await saveAll(students);
  }
}
