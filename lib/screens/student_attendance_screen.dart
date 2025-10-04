import 'package:flutter/material.dart';
import '../services/google_sheets_service.dart';
import '../models/person.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import 'package:http/http.dart' as http;

class StudentAttendanceScreen extends StatefulWidget {
  @override
  _StudentAttendanceScreenState createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  List<Person> students = [];
  bool isLoading = true;
  bool isSubmitting = false;
  String? selectedBatch;
  static String get _webAppUrl => AppConfig.GOOGLE_APPS_SCRIPT_URL;

  

  @override
  void initState() {
    super.initState();
    // Get the batch from route arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is String) {
        setState(() {
          selectedBatch = args;
        });
        _loadStudents();
      }
    });
  }

  Future<void> _loadStudents() async {
    if (selectedBatch == null) return;
    
    try {
      List<Map<String, dynamic>> studentsData;
      
      if (selectedBatch == 'Class_11') {
        studentsData = await GoogleSheetsService.getClass11Students();
      } else if (selectedBatch == 'Class_12') {
        studentsData = await GoogleSheetsService.getClass12Students();
      } else {
        studentsData = await GoogleSheetsService.getAllStudents();
      }
      
      setState(() {
        students = studentsData.map((data) => Person.fromMap(data)).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorDialog('Failed to load students data');
    }
  }

  Future<void> _submitAttendance() async {
    setState(() {
      isSubmitting = true;
    });

    final attendanceData = students.map((student) => {
      'rollNumber': student.rollNumber,
      'name': student.name,
      'attendanceStatus': student.attendanceStatus,
    }).toList();
  
    bool success;
    if (selectedBatch == 'Class_11') {
      success = await GoogleSheetsService.submitClass11Attendance(attendanceData);
    } else if (selectedBatch == 'Class_12') {
      success = await GoogleSheetsService.submitClass12Attendance(attendanceData);
    } else {
      success = await GoogleSheetsService.submitStudentAttendance(attendanceData);
    }

    setState(() {
      isSubmitting = false;
    });
  final response = await http.get(Uri.parse('$_webAppUrl?action=getSheetsUrl'));
    if (response.statusCode == 302) {
      _showSuccessDialog();
      print('Attendance submitted successfully');
    } else {
      _showErrorDialog('Failed to submit attendance');
      print('Failed to submit attendance');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Success'),
        content: Text('Student attendance submitted successfully!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Go back to home
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(selectedBatch != null ? '${selectedBatch!.replaceAll('_', ' ')} Attendance' : 'Student Attendance'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                DateFormat('MMM dd, yyyy').format(DateTime.now()),
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: students.length,
              itemBuilder: (context, index) {
                return _buildStudentCard(students[index]);
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _submitAttendance,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isSubmitting
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                  'Submit Attendance',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Person student) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.green),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Roll No: ${student.rollNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                _buildAttendanceOption(student, 'present', 'Present', Colors.green),
                SizedBox(width: 8),
                _buildAttendanceOption(student, 'absent', 'Absent', Colors.red),
                SizedBox(width: 8),
                _buildAttendanceOption(student, 'late', 'Late', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceOption(Person student, String value, String label, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            student.attendanceStatus = value;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: student.attendanceStatus == value ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: student.attendanceStatus == value ? color : Colors.grey.shade400,
              width: 2,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: student.attendanceStatus == value ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}