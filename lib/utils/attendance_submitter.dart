import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

Future<void> submitAttendance(BuildContext context, String sheetName, String date, String month, List<Map<String, dynamic>> attendanceData) async {
  final url = Uri.parse("https://script.google.com/macros/s/AKfycbzriybKldAUUOeJljhHQhmeLkyHpEieyqk1XaJiMlJzqJk5-cRg6EbbS6lI4MYNyrE/exec");

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "action": "submitStudentAttendance",   // or "submitTeacherAttendance"
      "sheetName": sheetName,
      "date": date,
      "month": month,
      "data": attendanceData,
    }),
  );

  if (response.statusCode == 200) {
    final result = jsonDecode(response.body);

    if (result['success'] == true) {
      // ✅ Attendance saved
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Success"),
          content: Text(result['message'] ?? "Attendance saved successfully"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))
          ],
        ),
      );
    } else {
      // ❌ Attendance already marked or error
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text("Notice"),
          content: Text(result['message'] ?? "Attendance already marked for today."),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))
          ],
        ),
      );
    }
  } else {
    // 🚨 Server/Network error
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Error: Unable to submit attendance")),
    );
  }
}
