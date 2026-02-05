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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Students List')),

      body: Column(
        children: [
          Container(height: 70, child: _searchField()),
          Expanded(
            child: FutureBuilder(
              future: SharedPrefService.getAllStudents(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Text('No Student data exists');
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }

                List<Student>? students = snapshot.data;

                // log('${snapshot.data}');

                students?.sort((a, b) => a.rollNo.compareTo(b.rollNo));

                return snapshot.data!.isEmpty
                    ? Center(
                        child: Text(
                          'No student data exists',
                          style: TextStyle(fontSize: 22),
                        ),
                      )
                    : ListView.builder(
                        itemCount: students?.length,
                        itemBuilder: (context, index) {
                          Student student = students![index];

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
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        UpdateStudentDetailsPage(
                                          rollNo: student.rollNo,
                                          firstName: student.firstName,
                                          lastName: student.lastName,
                                          state: student.state,
                                          studentClass: student.studentClass,
                                          cities: student.cities,
                                        ),
                                  ),
                                ).then((value) {
                                  setState(() {});
                                });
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
                      );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddStudentPage()),
          ).then((onValue) {
            setState(() {});
          });
          // await SharedPrefService.clearData();
          // setState(() {});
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

            height: 50,
            width: MediaQuery.sizeOf(context).width * 0.80,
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
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search e.g. Parth Rathod',
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 50,
              // width: MediaQuery.sizeOf(context).width * 0.1,
              decoration: BoxDecoration(
                border: BoxBorder.all(),
                borderRadius: BorderRadius.circular(20),
              ),
              child: PopupMenuButton(
                icon: Icon(CupertinoIcons.slider_horizontal_3),
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(
                      onTap: () {},
                      value: 'ascending',
                      child: Text('Ascending'),

                    ),
                    PopupMenuItem(
                      value: 'descending',
                      child: Text('Descending'),
                    ),
                  ];
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
