import 'dart:async';
import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';
import 'package:shared_pref_app/tasks/add_student_page.dart';
import 'package:shared_pref_app/tasks/update_student_details_page.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  final searchController = TextEditingController();

  List<Student> allStudents = [];
  List<Student> filteredStudents = [];

  Timer? _debounce;

  @override
  void initState() {
    loadStudents();
    super.initState();
  }

  Future<void> loadStudents() async {
    List<Student> students = await SharedPrefService.getAllStudents();

    setState(() {
      allStudents = students;
      filteredStudents = students;
    });
  }

  void onFilterSearch(String query) {
    if (_debounce?.isActive ?? false) {
      _debounce?.cancel();
    }

    _debounce = Timer(Duration(milliseconds: 500), () {
      searchFilter(query);
    });
  }

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
  }

  void searchFilter(String query) {
    if (query.isEmpty) {
      filteredStudents = allStudents;
      setState(() {});
      return;
    }

    setState(() {
      filteredStudents = allStudents.where((student) {
        String fullName = '${student.firstName} ${student.lastName}'
            .toLowerCase();

        return fullName.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Students List with Changed'),
        actions: [
          IconButton(
            onPressed: () {
              _showBottomSheet();
            },
            icon: Icon(CupertinoIcons.ellipsis_vertical),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 70, child: _searchField()),
          Expanded(
            child: filteredStudents.isEmpty
                ? Center(
                    child: Text(
                      'No student data exists.',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      Student student = filteredStudents[index];

                      return Card(
                        elevation: 5,
                        shadowColor: Colors.black,
                        margin: EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 10,
                        ),
                        child: ListTile(
                          minTileHeight: 90,
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdateStudentDetailsPage(
                                  rollNo: student.rollNo,
                                  firstName: student.firstName,
                                  lastName: student.lastName,
                                  state: student.state,
                                  studentClass: student.studentClass,
                                  cities: student.cities,
                                ),
                              ),
                            );

                            if (result != null && result is String) {
                              setState(() {
                                loadStudents();
                              });
                            } else {
                              loadStudents();
                            }
                          },
                          title: Text(
                            '${student.firstName} '
                            '${student.lastName}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Cities: ${student.cities.join(', ')}',
                            style: TextStyle(fontSize: 18),
                          ),
                          leading: Text(
                            '${student.rollNo}',
                            style: TextStyle(fontSize: 18),
                          ),
                          trailing: Text(
                            student.studentClass,
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          bool result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddStudentPage()),
          );

          if (result) {
            setState(() {
              loadStudents();
            });
          } else {
            setState(() {});
          }
        },
        backgroundColor: Colors.blue[400],
        child: Icon(Icons.add, size: 35, color: Colors.white),
      ),
    );
  }

  Widget _searchField() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),

            height: MediaQuery.sizeOf(context).height * 0.055,
            // height: 50,
            width: MediaQuery.sizeOf(context).width * 0.95,
            decoration: BoxDecoration(
              border: BoxBorder.all(),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              crossAxisAlignment: .start,
              children: [
                Icon(CupertinoIcons.search),
                SizedBox(width: 5),
                Expanded(
                  child: TextField(
                    onChanged: onFilterSearch,
                    autofocus: false,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search e.g. Parth Rathod',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<dynamic> _showBottomSheet() {
    List items = [
      "Name (A - Z)",
      "Name (Z - A)",
      "Roll No Ascending",
      "Roll No Descending",
    ];
    String? selectedValue;

    return showModalBottomSheet(
      constraints: BoxConstraints(maxHeight: 150),
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .start,
              children: [
                Text('Select Sort'),
                DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    items: items
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    hint: Text("Sort"),
                    value: selectedValue,
                    onChanged: (value) {
                      setState(() {
                        selectedValue = value;
                      });

                      if (selectedValue == "Name (A - Z)") {
                        filteredStudents.sort(
                          (a, b) => a.firstName.compareTo(b.firstName),
                        );
                        setState(() {});

                        log('Name: Ascending');
                        Navigator.pop(context);
                      } else if (selectedValue == "Name (Z - A)") {
                        filteredStudents.sort(
                          (a, b) => b.firstName.compareTo(a.firstName),
                        );
                        setState(() {});
                        log('Name: Descending');
                        Navigator.pop(context);
                      } else if (selectedValue == "Roll No Ascending") {
                        filteredStudents.sort(
                          (a, b) => a.rollNo.compareTo(b.rollNo),
                        );
                        setState(() {});
                        log('Roll no Ascending');
                        Navigator.pop(context);
                      } else if (selectedValue == "Roll No Descending") {
                        filteredStudents.sort(
                          (a, b) => b.rollNo.compareTo(a.rollNo),
                        );
                        setState(() {});
                        log('Roll no Descending');
                        Navigator.pop(context);
                      }
                    },

                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        color: Colors.blue[400],
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    buttonStyleData: ButtonStyleData(
                      decoration: BoxDecoration(
                        color: Colors.blue[400],
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
