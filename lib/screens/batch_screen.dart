import 'package:flutter/material.dart';

class BatchScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: Text('Select Batch'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Select Student Batch',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 50),
              _buildBatchButton(
                context,
                'Class 11',
                Icons.school,
                Colors.green,
                '/student-attendance',
                'Class_11',
              ),
              SizedBox(height: 30),
              _buildBatchButton(
                context,
                'Class 12',
                Icons.school,
                Colors.orange,
                '/student-attendance',
                'Class_12',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBatchButton(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      String route,
      String batchName,
      ) {
    return Container(
      width: double.infinity,
      height: 120,
      child: ElevatedButton(
        onPressed: () => Navigator.pushNamed(context, route, arguments: batchName),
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