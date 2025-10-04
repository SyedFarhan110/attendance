import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/batch_screen.dart';
import 'screens/student_attendance_screen.dart';
import 'screens/teacher_attendance_screen.dart';
import 'screens/teacher_auth_screen.dart';
import 'screens/attendance_report_screen.dart';

void main() {
  runApp(AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coaching Center Attendance',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/home': (context) => HomeScreen(),
        '/batch': (context) => BatchScreen(),
        '/student-attendance': (context) => StudentAttendanceScreen(),
        '/teacher-auth': (context) => TeacherAuthScreen(),
        '/teacher-attendance': (context) => TeacherAttendanceScreen(),
        '/attendance-reports': (context) => AttendanceReportScreen(),
      },
    );
  }
}