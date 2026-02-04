import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DisplayWithoutFutureBuilderPage extends StatefulWidget {
  const DisplayWithoutFutureBuilderPage({super.key});

  @override
  State<DisplayWithoutFutureBuilderPage> createState() =>
      _DisplayWithoutFutureBuilderPageState();
}

class _DisplayWithoutFutureBuilderPageState
    extends State<DisplayWithoutFutureBuilderPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchData();
    });
  }

  String firstName = '';
  String lastName = '';
  String state = '';
  String cls = '';
  int rollNo = 0;
  List<String> cities = [];

  void fetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      firstName = prefs.getString('firstName') ?? '';
      lastName = prefs.getString('lastName') ?? '';
      rollNo = prefs.getInt('rollNo') ?? 0;
      state = prefs.getString('state') ?? '';
      cls = prefs.getString('studentClass') ?? 'abc';
      cities = prefs.getStringList('selectedCities') ?? [];
    });

    log(firstName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Display Data')),
      body: Center(
        child: firstName.isNotEmpty
            ? Column(
                crossAxisAlignment: .center,
                children: [
                  Text(
                    'First Name: $firstName',
                    style: TextStyle(fontSize: 25),
                  ),
                  Text('Last Name: $lastName', style: TextStyle(fontSize: 25)),
                  Text("Roll No: $rollNo", style: TextStyle(fontSize: 25)),
                  Text('Class: $cls', style: TextStyle(fontSize: 25)),
                  Text('State: $state', style: TextStyle(fontSize: 25)),
                  Text(
                    'Cities: ${cities.join(', ')}',
                    style: TextStyle(fontSize: 25),
                  ),
                ],
              )
            : Text('No data saved'),
      ),
    );
  }
}
