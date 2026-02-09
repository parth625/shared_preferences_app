import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/services.dart';
import 'package:shared_pref_app/models/user.dart';
import 'package:shared_pref_app/services/shared_pref_service.dart';

class AddAndUpdateStudentPage extends StatefulWidget {
  final bool isUpdate;
  final int? rollNo;
  final String? firstName;
  final String? lastName;
  final String? studentClass;
  final String? state;
  final List<String>? cities;
  final bool? isFavourite;
  final bool isFavouriteAdd;

  const AddAndUpdateStudentPage({
    super.key,

    this.isUpdate = false,
    this.rollNo,
    this.firstName,
    this.lastName,
    this.cities,
    this.state,
    this.studentClass,
    this.isFavourite = false,
    this.isFavouriteAdd = false,
  });

  @override
  State<AddAndUpdateStudentPage> createState() =>
      _AddAndUpdateStudentPageState();
}

class _AddAndUpdateStudentPageState extends State<AddAndUpdateStudentPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();

  TextEditingController lastNameController = TextEditingController();

  TextEditingController rollNoController = TextEditingController();

  String? selectedClass;

  bool? isFavourite;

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
    if (!widget.isUpdate) {
      loadLastRollNo();
    }
    getStudentDetails();
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    rollNoController.dispose();
    super.dispose();
  }

  void getStudentDetails() {
    if (widget.isUpdate) {
      rollNoController.text = widget.rollNo.toString();
      firstNameController.text = widget.firstName ?? '';
      lastNameController.text = widget.lastName ?? '';
      selectedClass = widget.studentClass;
      selectedState = widget.state;
      cityList = stateCityMap[widget.state] ?? [];
      isFavourite = widget.isFavourite;
      // log('$isFavourite');

      selectedCities =
          widget.cities?.where((city) => cityList.contains(city)).toList() ??
          [];
    }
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
                  enabled: !widget.isUpdate,

                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter Roll no.',
                    label: Text('Roll No.'),
                    filled: widget.isUpdate ? true : false,
                    fillColor: Colors.grey.shade200,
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
                  initialItem: widget.isUpdate ? selectedClass : null,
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
                  initialItem: widget.isUpdate ? selectedState : null,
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
                  initialItems: widget.isUpdate ? selectedCities : null,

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

                /// Add to Favourite if Update
                widget.isUpdate
                    ? Row(
                        mainAxisAlignment: .spaceBetween,
                        children: [
                          Text('Add to Favourite'),
                          Switch(
                            value: isFavourite ?? false,
                            onChanged: (value) {
                              setState(() {
                                isFavourite = value;

                                setState(() {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        value
                                            ? 'Added to favourites'
                                            : 'Removed from favourites',
                                      ),
                                      backgroundColor: value
                                          ? Colors.green
                                          : Colors.red,
                                      duration: Duration(milliseconds: 700),
                                    ),
                                  );
                                });

                                SharedPrefService.updateStudent(
                                  Student(
                                    rollNo: int.parse(rollNoController.text),
                                    firstName: firstNameController.text,
                                    lastName: lastNameController.text,
                                    studentClass: selectedClass ?? '',
                                    state: selectedState ?? '',
                                    cities: selectedCities,
                                    isFavourite: isFavourite ?? false,
                                  ),
                                );
                              });
                            },
                          ),
                        ],
                      )
                    : SizedBox(),

                /// Buttons
                widget.isUpdate
                    ?
                      /// Update
                      Row(
                        spacing: 15,
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                _showDeleteDialog(context);
                              },
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                backgroundColor: Colors.red,
                              ),
                              child: Text(
                                'Delete',
                                style: TextStyle(
                                  fontSize: 22,
                                  color: Colors.white,
                                ),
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
                                    isFavourite: isFavourite ?? false,
                                  );

                                  try {
                                    await SharedPrefService.updateStudent(
                                      updatedStudent,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("Student data updated"),
                                        backgroundColor: Colors.green,
                                      ),
                                    );

                                    setState(() {});

                                    log('Updated');

                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Student data not updated",
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: Text(
                                'Update data',
                                style: TextStyle(
                                  fontSize: 22,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            String firstName = firstNameController.text;
                            String lastName = lastNameController.text;
                            int rollNo = int.parse(rollNoController.text);
                            String studentClass = selectedClass ?? '';
                            String state = selectedState ?? '';
                            List<String> cities = selectedCities;

                            Student student = widget.isFavouriteAdd
                                ? Student(
                                    rollNo: rollNo,
                                    firstName: firstName,
                                    lastName: lastName,
                                    studentClass: studentClass,
                                    state: state,
                                    cities: cities,
                                    isFavourite: true,
                                  )
                                : Student(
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
                              if (!context.mounted) return;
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

  Future _showDeleteDialog(BuildContext context) {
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
                await SharedPrefService.deleteStudent(widget.rollNo!).then((_) {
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
