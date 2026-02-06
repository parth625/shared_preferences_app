import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/services.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';

class AddStudentPage extends StatefulWidget {
  const AddStudentPage({super.key});

  @override
  State<AddStudentPage> createState() => _AddStudentPageState();
}

class _AddStudentPageState extends State<AddStudentPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();

  TextEditingController lastNameController = TextEditingController();

  TextEditingController rollNoController = TextEditingController();

  String? selectedClass;

  final Map<String, List<String>> stateCityMap = {
    'Gujarat': ['Ahmedabad', 'Surat', 'Vadodara', 'Rajkot', 'Savarkundla'],
    'Maharashtra': ['Mumbai', 'Pune', 'Nagpur'],
    'Rajasthan': ['Jaipur', 'Udaipur', 'Jodhpur'],
  };

  final List<String> studentClasses = ["A", "B", "C"];

  /// Selected State
  String? selectedState;

  /// List of selected cities from dropdown
  List<String> selectedCities = [];

  /// List of cities
  List<String> cityList = [];

  int? lastRollNo, nextRollNo;

  @override
  void initState() {
    super.initState();
    loadLastRollNo();
  }

  Future<void> loadLastRollNo() async {
    lastRollNo = await SharedPrefService.getLastStudentRollNo();

    setState(() {
      nextRollNo = (lastRollNo ?? 0) + 1;
      rollNoController.text = nextRollNo.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('User Form')),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Container(
            padding: EdgeInsets.all(10),
            margin: EdgeInsets.only(top: 20),
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                // Roll no
                TextFormField(
                  controller: rollNoController,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter Roll no.',
                    label: Text('Roll No.'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter roll no";
                    }
                    return null;
                  },
                ),

                // First Name
                TextFormField(
                  controller: firstNameController,
                  decoration: InputDecoration(
                    hintText: 'Enter First Name',
                    label: Text('First Name'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter first name";
                    }
                    return null;
                  },
                ),

                // Last name
                TextFormField(
                  controller: lastNameController,
                  decoration: InputDecoration(
                    hintText: 'Enter Last Name',
                    label: Text('Last Name'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter last name";
                    }
                    return null;
                  },
                ),

                // Student's class
                CustomDropdown(
                  items: studentClasses,

                  hintText: "Select Class",

                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please select class";
                    }
                    return null;
                  },

                  decoration: CustomDropdownDecoration(
                    closedBorder: BoxBorder.all(),

                    closedFillColor: Colors.transparent,
                  ),
                  onChanged: (value) {
                    setState(() {
                      selectedClass = value;
                    });
                  },
                ),

                CustomDropdown(
                  hintText: "Select State",
                  items: stateCityMap.keys.toList(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please select your state";
                    }
                    return null;
                  },
                  decoration: CustomDropdownDecoration(
                    closedBorder: BoxBorder.all(),
                    closedFillColor: Colors.transparent,
                  ),

                  onChanged: (value) {
                    setState(() {
                      selectedState = value;

                      cityList = stateCityMap[value] ?? [];

                      selectedCities.clear();
                    });
                  },
                ),

                CustomDropdown.multiSelectSearch(
                  hintText: "Select cities",
                  enabled: selectedState != null,
                  items: cityList,

                  disabledDecoration: CustomDropdownDisabledDecoration(
                    border: BoxBorder.all(),
                  ),
                  listValidator: (value) {
                    if (selectedCities.isEmpty) {
                      return "Please select at least one city";
                    }
                    return null;
                  },
                  decoration: CustomDropdownDecoration(
                    closedBorder: BoxBorder.all(),
                    closedFillColor: Colors.transparent,
                  ),
                  onListChanged: (values) {
                    setState(() {
                      selectedCities = values;
                    });
                  },
                ),

                ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      String firstName = firstNameController.text;
                      String lastName = lastNameController.text;
                      int rollNo = int.parse(rollNoController.text);
                      String studentClass = selectedClass ?? '';
                      String state = selectedState ?? '';
                      List<String> cities = selectedCities;

                      Student student = Student(
                        rollNo: rollNo,
                        firstName: firstName,
                        lastName: lastName,
                        studentClass: studentClass,
                        state: state,
                        cities: cities,
                      );

                      try {
                        await SharedPrefService.addStudent(student);

                        setState(() {});

                        log('Added');

                        Navigator.pop(context, true);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Student with Roll no $rollNo already exists",
                            ),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(200, 50),
                    backgroundColor: Colors.blue[400],
                  ),
                  child: Text(
                    'Add Student',
                    style: TextStyle(fontSize: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
