import 'dart:convert';

import 'package:shared_pref_app/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static String key = 'students';
  static String favKey = 'favourite_students';

  /// Fetch all student list
  static Future<List<Student>> getAllStudents() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? jsonString = prefs.getString(key);

    if (jsonString == null) {
      return [];
    }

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

  /// Add student
  static Future<void> addStudent(Student student) async {
    List<Student> students = await getAllStudents();

    bool isExists = students.any((e) => e.rollNo == student.rollNo);

    if (isExists) {
      throw Exception("Student with roll no ${student.rollNo} already exists");
    }

    students.add(student);

    await saveAll(students);

    setLastStudentRollNo(students);
  }

  /// Delete the student
  static Future<void> deleteStudent(int rollNo) async {
    // await SharedPreferences.getInstance();

    List<Student> students = await getAllStudents();

    students.removeWhere((e) => e.rollNo == rollNo);

    await saveAll(students);

    setLastStudentRollNo(students);
  }

  /// Update student details
  static Future<void> updateStudent(Student updatedStudent) async {
    List<Student> students = await getAllStudents();

    int index = students.indexWhere(
      (student) => student.rollNo == updatedStudent.rollNo,
    );

    if (index != -1) {
      // students.insert(index, updatedStudent);

      students[index] = updatedStudent;

      await saveAll(students);
    } else {
      throw Exception("Student not found");
    }
  }

  /// Clear all shared preferences data
  static Future<void> clearData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.clear();
  }

  static Future<void> setLastStudentRollNo(List<Student> students) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    students.sort((a, b) => b.rollNo.compareTo(a.rollNo));

    await prefs.setInt('last_roll_no', students[0].rollNo);
  }

  static Future<int> getLastStudentRollNo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getInt('last_roll_no') ?? 0;
  }
}
