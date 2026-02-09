import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DisplayPage extends StatefulWidget {
  const DisplayPage({super.key});

  @override
  State<DisplayPage> createState() => _DisplayPageState();
}

class _DisplayPageState extends State<DisplayPage> {
  String firstName = '';
  String lastName = '';
  String state = '';
  String cls = '';
  int rollNo = 0;
  List<String> cities = [];

  Future<Map<String, dynamic>> fetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final Map<String, dynamic> userData = {
      'firstName': prefs.getString('firstName') ?? '',
      'lastName': prefs.getString('lastName') ?? '',
      'rollNo': prefs.getInt('rollNo') ?? 0,
      'state': prefs.getString('state') ?? '',
      'studentClass': prefs.getString('studentClass') ?? 'abc',
      'cities': prefs.getStringList('selectedCities') ?? [],
    };

    log(firstName);

    return userData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Student data')),
      body: Center(
        child: FutureBuilder(
          future: fetchData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator();
            }

            if (!snapshot.hasData) {
              return CircularProgressIndicator();
            }

            var data = snapshot.data;

            return data?['firstName'] == ''
                ? Center(child: Text('No data saved'))
                : Column(
                    mainAxisAlignment: .center,
                    children: [
                      Text(
                        'First Name: ${data?['firstName']}',
                        style: TextStyle(fontSize: 25),
                      ),
                      Text(
                        'Last Name: ${data?['lastName']}',
                        style: TextStyle(fontSize: 25),
                      ),
                      Text(
                        "Roll No: ${data?['rollNo']}",
                        style: TextStyle(fontSize: 25),
                      ),
                      Text(
                        'Class: ${data?['studentClass']}',
                        style: TextStyle(fontSize: 25),
                      ),
                      Text(
                        'State: ${data?['state']}',
                        style: TextStyle(fontSize: 25),
                      ),
                      Text(
                        'Cities: ${data?['cities'].join(', ')}',
                        style: TextStyle(fontSize: 25),
                      ),

                      ElevatedButton(
                        onPressed: () async {
                          SharedPreferences prefs =
                              await SharedPreferences.getInstance();

                          await prefs.clear();

                          if(!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Data cleared')),
                          );

                          setState(() {});
                        },
                        child: Text('Clear Data'),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }
}
