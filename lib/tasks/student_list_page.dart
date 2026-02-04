import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/pages/user_form_page.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';
import 'package:shared_pref_app/tasks/home_page.dart';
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
      appBar: AppBar(
        title: Text('Students List'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              ).then((onValue) {
                setState(() {});
              });
            },
            icon: Icon(CupertinoIcons.arrow_right),
          ),
        ],
      ),

      body: Center(
        child: FutureBuilder(
          future: SharedPrefService.getStudents(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Text('No Student data exists');
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            }

            List<Student>? students = snapshot.data;

            return ListView.builder(
              itemCount: students?.length,
              itemBuilder: (context, index) {
                Student student = students![index];

                return Card(
                  child: ListTile(
                    minTileHeight: 100,
                    onTap: () {
                      Navigator.push(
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
                    },
                    title: Text(
                      '${student.firstName} '
                      '${student.lastName}',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
    );
  }
}
