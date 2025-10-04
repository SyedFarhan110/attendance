import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../config/app_config.dart';

class GoogleSheetsServiceProduction {
  static String get _webAppUrl => AppConfig.GOOGLE_APPS_SCRIPT_URL;

  static const String _teachersSheet = 'Teachers';
  static const String _class11Sheet = 'Class_11';
  static const String _class12Sheet = 'Class_12';

  /// ---- Helper: safely parse JSON ----
  static dynamic _tryParseJson(String body) {
    try {
      return json.decode(body);
    } catch (_) {
      return null;
    }
  }

  /// ---- Get Teachers ----
  static Future<List<Map<String, dynamic>>> getTeachers() async {
    try {
      final response = await http.get(
        Uri.parse('$_webAppUrl?action=getTeachers&sheetName=$_teachersSheet'),
      );

      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        if (data != null && data['teachers'] != null) {
          return List<Map<String, dynamic>>.from(data['teachers']);
        }
      }
      throw Exception('Failed to load teachers');
    } catch (e) {
      print('Error fetching teachers: $e');
      return [];
    }
  }

  /// ---- Get Students ----
  static Future<List<Map<String, dynamic>>> getClass11Students() async {
    try {
      final response = await http.get(
        Uri.parse('$_webAppUrl?action=getStudents&sheetName=$_class11Sheet'),
      );
      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        if (data != null && data['students'] != null) {
          return List<Map<String, dynamic>>.from(data['students']);
        }
      }
      throw Exception('Failed to load Class 11 students');
    } catch (e) {
      print('Error fetching Class 11 students: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getClass12Students() async {
    try {
      final response = await http.get(
        Uri.parse('$_webAppUrl?action=getStudents&sheetName=$_class12Sheet'),
      );
      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        if (data != null && data['students'] != null) {
          return List<Map<String, dynamic>>.from(data['students']);
        }
      }
      throw Exception('Failed to load Class 12 students');
    } catch (e) {
      print('Error fetching Class 12 students: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getAllStudents() async {
    try {
      final class11Students = await getClass11Students();
      final class12Students = await getClass12Students();

      return [
        ...class11Students.map((s) => {...s, 'class': '11'}),
        ...class12Students.map((s) => {...s, 'class': '12'}),
      ];
    } catch (e) {
      print('Error fetching all students: $e');
      return [];
    }
  }

  /// ---- Attendance Check ----
  static Future<bool> isAttendanceMarkedForDate(String sheetName, String date) async {
    try {
      final response = await http.get(
        Uri.parse('$_webAppUrl?action=checkAttendance&sheetName=$sheetName&date=$date'),
      );

      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        return data != null && data['attendanceMarked'] == true;
      }
      return false;
    } catch (e) {
      print('Error checking attendance: $e');
      return false;
    }
  }

  static Future<bool> isTeacherAttendanceMarkedForDate(String date) =>
      isAttendanceMarkedForDate(_teachersSheet, date);

  static Future<bool> isClass11AttendanceMarkedForDate(String date) =>
      isAttendanceMarkedForDate(_class11Sheet, date);

  static Future<bool> isClass12AttendanceMarkedForDate(String date) =>
      isAttendanceMarkedForDate(_class12Sheet, date);

  /// ---- Submit Attendance (Generic) ----
  static Future<bool> _submitAttendance({
    required String sheetName,
    required String action,
    required List<Map<String, dynamic>> data,
  }) async {
    try {
      final requestBody = {
        'action': action,
        'sheetName': sheetName,
        'data': data,
        'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'month': DateFormat('yyyy-MM').format(DateTime.now()),
      };

      final response = await http.post(
        Uri.parse(_webAppUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final responseData = _tryParseJson(response.body);

        if (responseData != null) {
          if (responseData['success'] == true || responseData['message'] != null) {
            return true;
          }
        }

        // If HTML or plain text response but status = 200 → still treat as success
        return true;
      }
      return false;
    } catch (e) {
      print('Error submitting attendance: $e');
      return false;
    }
  }

  /// ---- Submit Teacher & Students ----
  static Future<bool> submitTeacherAttendance(List<Map<String, dynamic>> data) =>
      _submitAttendance(sheetName: _teachersSheet, action: 'submitTeacherAttendance', data: data);

  static Future<bool> submitClass11Attendance(List<Map<String, dynamic>> data) =>
      _submitAttendance(sheetName: _class11Sheet, action: 'submitStudentAttendance', data: data);

  static Future<bool> submitClass12Attendance(List<Map<String, dynamic>> data) =>
      _submitAttendance(sheetName: _class12Sheet, action: 'submitStudentAttendance', data: data);

  /// ---- Reports ----
  static Future<Map<String, dynamic>> getAttendanceReport({
    required DateTime startDate,
    required DateTime endDate,
    String? sheetName,
  }) async {
    try {
      final params = {
        'action': 'getAttendanceReport',
        'startDate': DateFormat('yyyy-MM-dd').format(startDate),
        'endDate': DateFormat('yyyy-MM-dd').format(endDate),
      };
      if (sheetName != null) params['sheetName'] = sheetName;

      final query = params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      final response = await http.get(Uri.parse('$_webAppUrl?$query'));

      if (response.statusCode == 200) {
        return _tryParseJson(response.body) ?? {};
      }
      throw Exception('Failed to load report');
    } catch (e) {
      print('Error fetching report: $e');
      return {};
    }
  }

  /// ---- Daily Attendance ----
  static Future<List<Map<String, dynamic>>> getDailyAttendance(String sheetName, String date) async {
    try {
      final response = await http.get(
        Uri.parse('$_webAppUrl?action=getDailyAttendance&sheetName=$sheetName&date=$date'),
      );
      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        if (data != null && data['students'] != null) {
          return List<Map<String, dynamic>>.from(data['students']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching daily attendance: $e');
      return [];
    }
  }

  /// ---- Get Sheet URL ----
  static Future<String?> getGoogleSheetsUrl() async {
    try {
      final response = await http.get(Uri.parse('$_webAppUrl?action=getSheetsUrl'));
      if (response.statusCode == 200) {
        final data = _tryParseJson(response.body);
        return data?['url'];
      }
      return null;
    } catch (e) {
      print('Error fetching sheet URL: $e');
      return null;
    }
  }
}
