import 'package:flutter/material.dart';
import '../services/google_sheets_service.dart';
import '../services/google_sheets_service_production.dart';
import '../config/app_config.dart';

class DebugScreen extends StatefulWidget {
  @override
  _DebugScreenState createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  String _debugInfo = 'Loading...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _runDebugTest();
  }

  Future<void> _runDebugTest() async {
    setState(() {
      _isLoading = true;
      _debugInfo = 'Running debug test...\n';
    });

    String debugOutput = '';
    
    // Check configuration
    debugOutput += '=== CONFIGURATION ===\n';
    debugOutput += 'USE_MOCK_SERVICE: ${AppConfig.USE_MOCK_SERVICE}\n';
    debugOutput += 'GOOGLE_APPS_SCRIPT_URL: ${AppConfig.GOOGLE_APPS_SCRIPT_URL}\n';
    debugOutput += 'ENABLE_DEBUG_LOGS: ${AppConfig.ENABLE_DEBUG_LOGS}\n\n';

    // Test teachers data
    debugOutput += '=== TESTING TEACHERS (PRODUCTION) ===\n';
    try {
      final teachers = await GoogleSheetsServiceProduction.getTeachers();
      debugOutput += 'Teachers count: ${teachers.length}\n';
      if (teachers.isNotEmpty) {
        debugOutput += 'First teacher: ${teachers.first['name']}\n';
        debugOutput += 'First teacher roll: ${teachers.first['rollNumber']}\n';
      }
    } catch (e) {
      debugOutput += 'Error getting teachers: $e\n';
    }
    debugOutput += '\n';

    // Test Class 11 students
    debugOutput += '=== TESTING CLASS 11 STUDENTS (PRODUCTION) ===\n';
    try {
      final students = await GoogleSheetsServiceProduction.getClass11Students();
      debugOutput += 'Class 11 students count: ${students.length}\n';
      if (students.isNotEmpty) {
        debugOutput += 'First student: ${students.first['name']}\n';
        debugOutput += 'First student roll: ${students.first['rollNumber']}\n';
      }
    } catch (e) {
      debugOutput += 'Error getting Class 11 students: $e\n';
    }
    debugOutput += '\n';

    // Test Class 12 students
    debugOutput += '=== TESTING CLASS 12 STUDENTS (PRODUCTION) ===\n';
    try {
      final students = await GoogleSheetsServiceProduction.getClass12Students();
      debugOutput += 'Class 12 students count: ${students.length}\n';
      if (students.isNotEmpty) {
        debugOutput += 'First student: ${students.first['name']}\n';
        debugOutput += 'First student roll: ${students.first['rollNumber']}\n';
      }
    } catch (e) {
      debugOutput += 'Error getting Class 12 students: $e\n';
    }

    setState(() {
      _debugInfo = debugOutput;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Debug Information'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _runDebugTest,
                  child: Text('Refresh Test'),
                ),
                SizedBox(width: 16),
                if (_isLoading)
                  CircularProgressIndicator(),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugInfo,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expected Behavior:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('• This app now uses ONLY PRODUCTION Google Sheets service'),
                  Text('• No mock data will be used regardless of configuration'),
                  Text('• Check the console output for detailed network logs'),
                  Text('• If you see empty data, check your Google Apps Script URL'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
