import 'package:flutter/material.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/screens/admin/admin_attendance_screen.dart';
import 'package:smart_attendance/screens/admin/admin_dashboard.dart';
import 'package:smart_attendance/screens/admin/manage_office_screen.dart';
import 'package:smart_attendance/screens/admin/office_list_screen.dart';
import 'package:smart_attendance/screens/auth/login_screen.dart';
import 'package:smart_attendance/screens/auth/splash_screen.dart';
import 'package:smart_attendance/screens/employee/attendance_history.dart';
import 'package:smart_attendance/screens/employee/employee_dashboard.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> get routes => {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/admin-dashboard': (context) => const AdminDashboard(),
        '/employee-dashboard': (context) => const EmployeeDashboard(),
        '/attendance-history': (context) => const AttendanceHistoryScreen(),
        '/office-list': (context) => const OfficeListScreen(),
        '/admin-attendance': (context) => const AdminAttendanceScreen(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == '/manage-office') {
      final office = settings.arguments as OfficeModel?;
      return MaterialPageRoute(
        builder: (context) => ManageOfficeScreen(office: office),
      );
    }
    return null;
  }
}
