import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:intl/intl.dart';
import 'google_sheets_service_production.dart';

class AttendanceReportService {
    // Generate Excel report for attendance in horizontal format
  static Future<String?> generateExcelReport({
    required DateTime startDate,
    required DateTime endDate,
    String? sheetName,
    String? className,
  }) async {
    try {
      // Get detailed attendance data from Google Sheets
      final attendanceData = await _getDetailedAttendanceData(
        startDate: startDate,
        endDate: endDate,
        sheetName: sheetName,
      );

      if (attendanceData.isEmpty) {
        throw Exception('No attendance data found for the selected period');
      }

      // Create Excel file
      final excel = Excel.createExcel();
      final sheet = excel['Attendance Report'];

      // Get all unique dates and students
      final allDates = attendanceData.keys.toList()..sort();
      final allStudents = <String, Map<String, dynamic>>{};
      
      // Collect all students from all dates
      for (final dateData in attendanceData.values) {
        for (final student in dateData) {
          final rollNumber = student['rollNumber'] as String;
          if (!allStudents.containsKey(rollNumber)) {
            allStudents[rollNumber] = {
              'rollNumber': rollNumber,
              'name': student['name'],
            };
          }
        }
      }

      // Create headers: Date, Name, RollNo, then all dates
      final headers = ['Date', 'Name', 'RollNo', ...allDates.map((date) => DateFormat('dd/MM/yyyy').format(DateTime.parse(date)))];
      
      // Style for headers
      final headerStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.blue,
        fontColorHex: ExcelColor.white,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
      );

      // Add headers to the first row
      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Add student data rows
      int rowIndex = 1;
      final sortedStudents = allStudents.values.toList()
        ..sort((a, b) => (a['rollNumber'] as String).compareTo(b['rollNumber'] as String));

      for (final student in sortedStudents) {
        final rollNumber = student['rollNumber'] as String;
        final name = student['name'] as String;
        
        // Create row data: empty date, name, roll number, then attendance for each date
        final rowData = ['', name, rollNumber];
        
        for (final date in allDates) {
          final dateData = attendanceData[date] as List<dynamic>;
          final studentAttendance = dateData.firstWhere(
            (s) => s['rollNumber'] == rollNumber,
            orElse: () => {'isPresent': false},
          );
          
          rowData.add(studentAttendance['isPresent'] == true ? 'Present' : 'Absent');
        }

        // Add row to sheet
        for (int i = 0; i < rowData.length; i++) {
          final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: rowIndex));
          cell.value = TextCellValue(rowData[i].toString());
          
          // Style the attendance cells
          if (i >= 3) { // Attendance columns (after Date, Name, RollNo)
            final attendanceStatus = rowData[i].toString();
            if (attendanceStatus == 'Present') {
              cell.cellStyle = CellStyle(
                backgroundColorHex: ExcelColor.lightGreen,
                fontColorHex: ExcelColor.green,
                horizontalAlign: HorizontalAlign.Center,
                bold: true,
              );
            } else if (attendanceStatus == 'Absent') {
              cell.cellStyle = CellStyle(
                backgroundColorHex: ExcelColor.red,
                fontColorHex: ExcelColor.white,
                horizontalAlign: HorizontalAlign.Center,
                bold: true,
              );
            }
          } else {
            // Style for Name and RollNo columns
            cell.cellStyle = CellStyle(
              horizontalAlign: HorizontalAlign.Center,
              verticalAlign: VerticalAlign.Center,
            );
          }
        }
        rowIndex++;
      }

      // Set column widths
      sheet.setColumnWidth(0, 8);  // Date column
      sheet.setColumnWidth(1, 20); // Name column
      sheet.setColumnWidth(2, 12); // RollNo column
      
      // Set width for date columns
      for (int i = 3; i < headers.length; i++) {
        sheet.setColumnWidth(i, 10);
      }

      // Note: Border styling removed due to Excel package limitations

      // Save file
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'Attendance_Report_${DateFormat('yyyy-MM-dd').format(startDate)}_to_${DateFormat('yyyy-MM-dd').format(endDate)}${className != null ? '_$className' : ''}.xlsx';
      final filePath = '${directory.path}/$fileName';

      final fileBytes = excel.save();
      if (fileBytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);
        return filePath;
      }

      return null;
    } catch (e) {
      print('Error generating Excel report: $e');
      return null;
    }
  }

  // Helper method to get detailed attendance data by date
  static Future<Map<String, List<Map<String, dynamic>>>> _getDetailedAttendanceData({
    required DateTime startDate,
    required DateTime endDate,
    String? sheetName,
  }) async {
    // This method would need to be implemented to get daily attendance data
    // For now, we'll create a mock structure that matches the expected format
    // In a real implementation, you'd call your Google Sheets API to get this data
    
    final attendanceData = <String, List<Map<String, dynamic>>>{};
    
    // Generate sample data for demonstration
    DateTime currentDate = DateTime(startDate.year, startDate.month, startDate.day);
    final endDateTime = DateTime(endDate.year, endDate.month, endDate.day);
    
    while (currentDate.isBefore(endDateTime) || currentDate.isAtSameMomentAs(endDateTime)) {
      final dateStr = DateFormat('yyyy-MM-dd').format(currentDate);
      
      // Get students for this date (you would call your API here)
      final students = await _getStudentsForDate(dateStr, sheetName);
      if (students.isNotEmpty) {
        attendanceData[dateStr] = students;
      }
      
      currentDate = currentDate.add(Duration(days: 1));
    }
    
    return attendanceData;
  }

  // Helper method to get students for a specific date
  static Future<List<Map<String, dynamic>>> _getStudentsForDate(String date, String? sheetName) async {
    if (sheetName != null) {
      return await GoogleSheetsServiceProduction.getDailyAttendance(sheetName, date);
    } else {
      // Get from both Class 11 and Class 12
      final class11Students = await GoogleSheetsServiceProduction.getDailyAttendance('Class_11', date);
      final class12Students = await GoogleSheetsServiceProduction.getDailyAttendance('Class_12', date);
      return [...class11Students, ...class12Students];
    }
  }

  // Open Excel file
  static Future<bool> openExcelFile(String filePath) async {
    try {
      final result = await OpenFile.open(filePath);
      return result.type == ResultType.done;
    } catch (e) {
      print('Error opening Excel file: $e');
      return false;
    }
  }

  // Generate attendance summary for mobile display
  static Future<Map<String, dynamic>> generateAttendanceSummary({
    required DateTime startDate,
    required DateTime endDate,
    String? sheetName,
  }) async {
    try {
      final attendanceData = await GoogleSheetsServiceProduction.getAttendanceReport(
        startDate: startDate,
        endDate: endDate,
        sheetName: sheetName,
      );

      if (attendanceData.isEmpty) {
        return {
          'error': 'No attendance data found for the selected period',
          'students': [],
          'summary': {},
        };
      }

      final students = attendanceData['students'] as List<dynamic>? ?? [];
      final totalStudents = students.length;
      
      int goodAttendance = 0;
      int poorAttendance = 0;
      double totalAttendancePercentage = 0;

      for (final student in students) {
        final studentData = student as Map<String, dynamic>;
        final totalDays = studentData['totalDays'] ?? 0;
        final presentDays = studentData['presentDays'] ?? 0;
        final attendancePercentage = totalDays > 0 ? (presentDays / totalDays * 100) : 0;
        
        totalAttendancePercentage += attendancePercentage;
        
        if (attendancePercentage >= 75) {
          goodAttendance++;
        } else {
          poorAttendance++;
        }
      }

      final averageAttendance = totalStudents > 0 ? totalAttendancePercentage / totalStudents : 0;

      return {
        'students': students,
        'summary': {
          'totalStudents': totalStudents,
          'goodAttendance': goodAttendance,
          'poorAttendance': poorAttendance,
          'averageAttendance': averageAttendance,
          'startDate': DateFormat('yyyy-MM-dd').format(startDate),
          'endDate': DateFormat('yyyy-MM-dd').format(endDate),
          'sheetName': sheetName ?? 'All Sheets',
        },
      };
    } catch (e) {
      print('Error generating attendance summary: $e');
      return {
        'error': 'Failed to generate attendance summary: $e',
        'students': [],
        'summary': {},
      };
    }
  }

  // Get available date ranges for reports
  static Future<List<Map<String, dynamic>>> getAvailableDateRanges() async {
    try {
      // This would typically come from your Google Sheets service
      // For now, returning some sample date ranges
      final now = DateTime.now();
      final currentMonth = DateTime(now.year, now.month, 1);
      final lastMonth = DateTime(now.year, now.month - 1, 1);
      final currentWeek = now.subtract(Duration(days: now.weekday - 1));
      final lastWeek = currentWeek.subtract(Duration(days: 7));

      return [
        {
          'name': 'This Week',
          'startDate': currentWeek,
          'endDate': now,
        },
        {
          'name': 'Last Week',
          'startDate': lastWeek,
          'endDate': currentWeek.subtract(Duration(days: 1)),
        },
        {
          'name': 'This Month',
          'startDate': currentMonth,
          'endDate': now,
        },
        {
          'name': 'Last Month',
          'startDate': lastMonth,
          'endDate': DateTime(now.year, now.month, 0),
        },
      ];
    } catch (e) {
      print('Error getting available date ranges: $e');
      return [];
    }
  }
}
