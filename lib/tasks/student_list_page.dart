import 'dart:async';
import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';
import 'package:shared_pref_app/tasks/add_and_update_student_page.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage>
    with SingleTickerProviderStateMixin {
  TextEditingController searchController = TextEditingController();
  TabController? _tabBarController;

  List<Student> allStudents = [];
  List<Student> filteredStudents = [];
  List<int> favStudents = [];

  Timer? _debounce;

  @override
  void initState() {
    _tabBarController = TabController(length: 2, vsync: this);
    loadStudents();

    super.initState();
  }

  /// Fetch all students
  Future<void> loadStudents() async {
    List<Student> students = await SharedPrefService.getAllStudents();

    setState(() {
      allStudents = students;
      filteredStudents = students;
    });
  }

  /// Search on debounce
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

  /// Search student by name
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
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: Text('Students List'),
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
          TabBar(
            controller: _tabBarController,
            padding: EdgeInsets.only(top: 10),

            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Colors.blue,
            tabs: [
              Text(
                'Students',
                style: TextStyle(fontSize: 20, color: Colors.black),
              ),
              Text(
                'Favourite',
                style: TextStyle(fontSize: 20, color: Colors.black),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabBarController,
              physics: NeverScrollableScrollPhysics(),

              children: [_studentList(), _favouriteStudentList()],
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          bool isFavouriteAdd = _tabBarController?.index == 1;
          bool result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddAndUpdateStudentPage(isFavouriteAdd: isFavouriteAdd),
            ),
          );

          if (result) {
            setState(() {
              loadStudents();
            });

            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Student added'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            setState(() {});
          }
        },
        backgroundColor: Colors.blue[500],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        child: Icon(Icons.add, size: 35, color: Colors.white),
      ),
    );
  }

  Widget _studentList() {
    return Column(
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
                      elevation: 0,
                      shadowColor: Colors.black,
                      margin: EdgeInsets.symmetric(horizontal: 5, vertical: 10),

                      child: Dismissible(
                        key: Key(student.rollNo.toString()),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.endToStart) {
                            await _showDeleteDialog(
                              context,
                              filteredStudents,
                              index,
                            );
                            log('Deleted');
                          } else if (direction == DismissDirection.startToEnd) {
                            student.isFavourite = !student.isFavourite;

                            SharedPrefService.updateStudent(student);
                            setState(() {});

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  student.isFavourite
                                      ? 'Added to favourites'
                                      : 'Removed from favourites',
                                ),
                                backgroundColor: student.isFavourite
                                    ? Colors.green
                                    : Colors.red,
                                duration: Duration(milliseconds: 500),
                              ),
                            );
                          }
                          return null;
                        },
                        secondaryBackground: Container(
                          color: Colors.red[500],
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 20),
                          child: Icon(CupertinoIcons.delete),
                        ),

                        background: Container(
                          color: Colors.green[500],
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.only(left: 20),
                          child: Icon(CupertinoIcons.star),
                        ),
                        child: _studentTile(student),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  /// Student List tile
  Widget _studentTile(Student student) {
    return ListTile(
      isThreeLine: false,
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddAndUpdateStudentPage(
              rollNo: student.rollNo,
              firstName: student.firstName,
              lastName: student.lastName,
              state: student.state,
              studentClass: student.studentClass,
              cities: student.cities,
              isUpdate: true,
              isFavourite: student.isFavourite,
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
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            'Cities: ${student.cities.join(', ')}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 18),
          ),
          Text(
            'Class: ${student.studentClass}',
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
      leading: SizedBox(
        width: 70,
        child: Center(
          child: CircleAvatar(
            radius: 27,
            backgroundColor: Colors.blueGrey[100],
            child: Text('${student.rollNo}', style: TextStyle(fontSize: 18)),
          ),
        ),
      ),
      trailing: Row(
        mainAxisSize: .min,
        mainAxisAlignment: .end,
        children: [
          IconButton(
            onPressed: () {
              setState(() {
                student.isFavourite = !student.isFavourite;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      student.isFavourite
                          ? 'Added to favourites'
                          : 'Removed from favourites',
                    ),
                    backgroundColor: student.isFavourite
                        ? Colors.green
                        : Colors.red[500],
                    duration: Duration(milliseconds: 700),
                  ),
                );

                SharedPrefService.updateStudent(student);
              });
            },
            icon: student.isFavourite
                ? Icon(Icons.star, color: Colors.amber)
                : Icon(Icons.star_border_outlined),
          ),
        ],
      ),
    );
  }

  /// Favourite Student's list
  Widget _favouriteStudentList() {
    List<Student>? favouriteList = filteredStudents
        .where((student) => student.isFavourite == true)
        .toList();
    return ListView.builder(
      itemCount: favouriteList.length,
      itemBuilder: (context, index) {
        Student student = favouriteList[index];

        return Dismissible(
          key: Key(student.rollNo.toString()),
          confirmDismiss: (direction) async {
            if (direction == DismissDirection.endToStart) {
              student.isFavourite = !student.isFavourite;
              SharedPrefService.updateStudent(student);
              setState(() {});

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Removed from favourites')),
              );
              // await _showDeleteDialog(context, filteredStudents, index);
              log('Deleted');
            }
            return null;
          },
          background: Container(color: Colors.white),

          secondaryBackground: Container(
            color: Colors.red[500],
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 20),
            child: Icon(CupertinoIcons.delete),
          ),
          child: _studentTile(student),
        );
      },
    );
  }

  /// Searchbar
  Widget _searchField() {
    return Container(
      color: Colors.transparent,
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 15),

        height: MediaQuery.sizeOf(context).height * 0.055,

        width: MediaQuery.sizeOf(context).width * 0.95,
        decoration: BoxDecoration(
          color: Colors.grey[100],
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
                onTapOutside: (event) {},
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
    );
  }

  /// Bottom sheet for sorting option
  Future<dynamic> _showBottomSheet() {
    List items = ["Name (A - Z)", "Name (Z - A)", "Roll No ↓", "Roll No ↑"];
    String? selectedValue = "Roll No ↓";

    return showModalBottomSheet(
      constraints: BoxConstraints(maxHeight: 300),
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            // height: 300,
            width: MediaQuery.sizeOf(context).width,
            child: Column(
              mainAxisAlignment: .start,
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
                      } else if (selectedValue == "Roll No ↓") {
                        filteredStudents.sort(
                          (a, b) => a.rollNo.compareTo(b.rollNo),
                        );
                        setState(() {});
                        log('Roll no Ascending');
                        Navigator.pop(context);
                      } else if (selectedValue == "Roll No ↑") {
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
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    buttonStyleData: ButtonStyleData(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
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

  Future _showDeleteDialog(
    BuildContext context,
    List<Student> studentList,
    int index,
  ) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete'),
          content: Text(
            'Are you sure you want to delete this record?',
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: Text(
                'No',
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
            ),
            TextButton(
              onPressed: () async {
                await SharedPrefService.deleteStudent(
                  studentList[index].rollNo,
                ).then((_) {
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  studentList.removeAt(index);
                  setState(() {});
                });
                log('Deleted');
              },
              child: Text(
                'Yes',
                style: TextStyle(fontSize: 18, color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
