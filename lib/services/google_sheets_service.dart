import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import 'google_sheets_service_production.dart';

class GoogleSheetsService {
  // Delegate all calls to the production service - NO MOCK DATA
  static Future<List<Map<String, dynamic>>> getTeachers() async {
    return await GoogleSheetsServiceProduction.getTeachers();
  }

  static Future<List<Map<String, dynamic>>> getClass11Students() async {
    return await GoogleSheetsServiceProduction.getClass11Students();
  }

  static Future<List<Map<String, dynamic>>> getClass12Students() async {
    return await GoogleSheetsServiceProduction.getClass12Students();
  }

  static Future<List<Map<String, dynamic>>> getAllStudents() async {
    return await GoogleSheetsServiceProduction.getAllStudents();
  }

  static Future<bool> isAttendanceMarkedForDate(String sheetName, String date) async {
    return await GoogleSheetsServiceProduction.isAttendanceMarkedForDate(sheetName, date);
  }

  static Future<bool> isTeacherAttendanceMarkedForDate(String date) async {
    return await GoogleSheetsServiceProduction.isTeacherAttendanceMarkedForDate(date);
  }

  static Future<bool> isClass11AttendanceMarkedForDate(String date) async {
    return await GoogleSheetsServiceProduction.isClass11AttendanceMarkedForDate(date);
  }

  static Future<bool> isClass12AttendanceMarkedForDate(String date) async {
    return await GoogleSheetsServiceProduction.isClass12AttendanceMarkedForDate(date);
  }

  static Future<bool> submitTeacherAttendance(List<Map<String, dynamic>> attendanceData) async {
    return await GoogleSheetsServiceProduction.submitTeacherAttendance(attendanceData);
  }

  static Future<bool> submitClass11Attendance(List<Map<String, dynamic>> attendanceData) async {
    return await GoogleSheetsServiceProduction.submitClass11Attendance(attendanceData);
  }

  static Future<bool> submitClass12Attendance(List<Map<String, dynamic>> attendanceData) async {
    return await GoogleSheetsServiceProduction.submitClass12Attendance(attendanceData);
  }

  static Future<Map<String, dynamic>> getAttendanceReport({
    required DateTime startDate,
    required DateTime endDate,
    String? sheetName,
  }) async {
    return await GoogleSheetsServiceProduction.getAttendanceReport(
      startDate: startDate,
      endDate: endDate,
      sheetName: sheetName,
    );
  }

  static Future<String?> getGoogleSheetsUrl() async {
    return await GoogleSheetsServiceProduction.getGoogleSheetsUrl();
  }

  // Legacy methods for backward compatibility
  static Future<List<Map<String, dynamic>>> getStudents() async {
    return await getAllStudents();
  }

  static Future<bool> submitStudentAttendance(List<Map<String, dynamic>> attendanceData) async {
    return await submitClass11Attendance(attendanceData);
  }
}