import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: Text('Attendance System'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Select Attendance Type',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 50),
              _buildAttendanceButton(
                context,
                'Student Attendance',
                Icons.person,
                Colors.green,
                '/batch-selection',
              ),
              SizedBox(height: 30),
              _buildAttendanceButton(
                context,
                'Teacher Attendance',
                Icons.person_4,
                Colors.orange,
                '/teacher-auth',
              ),
              SizedBox(height: 30),
              _buildAttendanceButton(
                context,
                'Attendance Reports',
                Icons.assessment,
                Colors.purple,
                '/attendance-reports',
              ),
              SizedBox(height: 30),
              _buildAttendanceButton(
                context,
                'Debug Info',
                Icons.bug_report,
                Colors.red,
                '/debug',
              ),
              SizedBox(height: 30),
              _buildAttendanceButton(
                context,
                'Test Connection',
                Icons.wifi_find,
                Colors.teal,
                '/test-connection',
              ),
              SizedBox(height: 50), // Extra spacing at bottom for better scrolling
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceButton(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      String route,
      ) {
    return Container(
      width: double.infinity,
      height: 120,
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
