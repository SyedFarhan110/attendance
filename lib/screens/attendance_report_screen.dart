import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/attendance_report_service.dart';
import '../services/google_sheets_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AttendanceReportScreen extends StatefulWidget {
  @override
  _AttendanceReportScreenState createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  DateTime _startDate = DateTime.now().subtract(Duration(days: 7));
  DateTime _endDate = DateTime.now();
  String? _selectedSheet;
  bool _isLoading = false;
  Map<String, dynamic>? _attendanceSummary;
  String? _errorMessage;

  final List<String> _sheetOptions = [
    'All Sheets',
    'Teachers',
    'Class_11',
    'Class_12',
  ];

  @override
  void initState() {
    super.initState();
    _loadAttendanceSummary();
  }

  Future<void> _loadAttendanceSummary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final summary = await AttendanceReportService.generateAttendanceSummary(
        startDate: _startDate,
        endDate: _endDate,
        sheetName: _selectedSheet == 'All Sheets' ? null : _selectedSheet,
      );

      if (summary.containsKey('error')) {
        setState(() {
          _errorMessage = summary['error'];
        });
      } else {
        setState(() {
          _attendanceSummary = summary;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load attendance data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadAttendanceSummary();
    }
  }

  Future<void> _generateExcelReport() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final filePath = await AttendanceReportService.generateExcelReport(
        startDate: _startDate,
        endDate: _endDate,
        sheetName: _selectedSheet == 'All Sheets' ? null : _selectedSheet,
        className: _selectedSheet,
      );

      if (filePath != null) {
        final success = await AttendanceReportService.openExcelFile(filePath);
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Excel report generated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Excel report saved to: $filePath'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate Excel report'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _openGoogleSheets() async {
    try {
      final url = await GoogleSheetsService.getGoogleSheetsUrl();
      if (url != null) {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open Google Sheets'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google Sheets URL not available'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening Google Sheets: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        title: Text('Attendance Reports'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Date Range Selection
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Date Range',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateButton(
                              'From: ${DateFormat('MMM dd, yyyy').format(_startDate)}',
                              () => _selectDateRange(),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: _buildDateButton(
                              'To: ${DateFormat('MMM dd, yyyy').format(_endDate)}',
                              () => _selectDateRange(),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedSheet,
                        decoration: InputDecoration(
                          labelText: 'Select Sheet',
                          border: OutlineInputBorder(),
                        ),
                        items: _sheetOptions.map((String sheet) {
                          return DropdownMenuItem<String>(
                            value: sheet,
                            child: Text(sheet),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedSheet = newValue;
                          });
                          _loadAttendanceSummary();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _generateExcelReport,
                      icon: Icon(Icons.download),
                      label: Text('Download Excel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _openGoogleSheets,
                      icon: Icon(Icons.table_chart),
                      label: Text('View in Sheets'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Loading Indicator
              if (_isLoading)
                Center(
                  child: CircularProgressIndicator(),
                ),

              // Error Message
              if (_errorMessage != null)
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                  ),
                ),

              // Attendance Summary
              if (_attendanceSummary != null && !_isLoading)
                Expanded(
                  child: _buildAttendanceSummary(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateButton(String text, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Text(text),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  Widget _buildAttendanceSummary() {
    final summary = _attendanceSummary!['summary'] as Map<String, dynamic>;
    final students = _attendanceSummary!['students'] as List<dynamic>;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attendance Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),

            // Summary Stats
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Students',
                    summary['totalStudents'].toString(),
                    Colors.blue,
                    Icons.people,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Good Attendance',
                    summary['goodAttendance'].toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Poor Attendance',
                    summary['poorAttendance'].toString(),
                    Colors.red,
                    Icons.cancel,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    'Average %',
                    '${summary['averageAttendance'].toStringAsFixed(1)}%',
                    Colors.orange,
                    Icons.percent,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),

            // Students List
            Text(
              'Student Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: students.length,
                itemBuilder: (context, index) {
                  final student = students[index] as Map<String, dynamic>;
                  final totalDays = student['totalDays'] ?? 0;
                  final presentDays = student['presentDays'] ?? 0;
                  final attendancePercentage = totalDays > 0 ? (presentDays / totalDays * 100) : 0;
                  final isGoodAttendance = attendancePercentage >= 75;

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 2),
                    color: isGoodAttendance ? Colors.green.shade50 : Colors.red.shade50,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isGoodAttendance ? Colors.green : Colors.red,
                        child: Icon(
                          isGoodAttendance ? Icons.check : Icons.close,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(student['name'] ?? 'Unknown'),
                      subtitle: Text('Roll: ${student['rollNumber'] ?? 'N/A'}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${attendancePercentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isGoodAttendance ? Colors.green : Colors.red,
                            ),
                          ),
                          Text(
                            '$presentDays/$totalDays',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
