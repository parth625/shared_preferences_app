import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';

class UpdateStudentDetailsPage extends StatefulWidget {
  final int rollNo;
  final String firstName;
  final String lastName;
  final String studentClass;
  final String state;
  final List<String> cities;

  const UpdateStudentDetailsPage({
    super.key,
    required this.rollNo,
    required this.firstName,
    required this.lastName,
    required this.studentClass,
    required this.state,
    required this.cities,
  });

  @override
  State<UpdateStudentDetailsPage> createState() =>
      _UpdateStudentDetailsPageState();
}

class _UpdateStudentDetailsPageState extends State<UpdateStudentDetailsPage> {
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

  @override
  void initState() {
    super.initState();
    rollNoController.text = widget.rollNo.toString();
    firstNameController.text = widget.firstName;
    lastNameController.text = widget.lastName;
    selectedClass = widget.studentClass;
    selectedState = widget.state;
    cityList = stateCityMap[widget.state] ?? [];

    selectedCities = widget.cities
        .where((city) => cityList.contains(city))
        .toList();
  }

  @override
  void dispose() {
    super.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    rollNoController.dispose();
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
            child: Column(
              mainAxisAlignment: .center,
              spacing: 20,
              children: [
                // Roll no
                TextFormField(
                  controller: rollNoController,
                  enabled: false,

                  style: TextStyle(color: Colors.black87),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter Roll no.',
                    filled: true,
                    fillColor: Colors.grey.shade200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    disabledBorder: OutlineInputBorder(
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
                  // initialValue: widget.firstName,
                  decoration: InputDecoration(
                    hintText: 'Enter First Name',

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
                  initialItem: widget.studentClass,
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
                  initialItem: widget.state,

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
                  initialItems: selectedCities,
                  listValidator: (value) {
                    if (value.isEmpty) {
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

                Row(
                  spacing: 15,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          _showDialog(context);
                        },
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          backgroundColor: Colors.red,
                        ),
                        child: Text(
                          'Delete',
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          backgroundColor: Colors.green,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            String firstName = firstNameController.text;
                            String lastName = lastNameController.text;
                            int rollNo = int.parse(rollNoController.text);
                            String studentClass = selectedClass ?? '';
                            String state = selectedState ?? '';
                            List<String> cities = selectedCities;


                            Student updatedStudent = Student(
                              rollNo: rollNo,
                              firstName: firstName,
                              lastName: lastName,
                              studentClass: studentClass,
                              state: state,
                              cities: cities,
                            );

                            try {
                              await SharedPrefService.updateStudent(
                                updatedStudent,
                              );

                              setState(() {});

                              log('Updated');

                              if (!context.mounted) return;
                              Navigator.pop(context);
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Student data not updated"),
                                ),
                              );
                            }
                          }
                        },
                        child: Text(
                          'Update data',
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future _showDialog(BuildContext context) {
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
                await SharedPrefService.deleteStudent(widget.rollNo).then((_) {
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  Navigator.pop(context);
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
