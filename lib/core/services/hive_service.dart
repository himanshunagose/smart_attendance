import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_attendance/core/constants/app_constants.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/models/user_model.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapters
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(OfficeModelAdapter());
    Hive.registerAdapter(AttendanceModelAdapter());

    // Open Boxes
    await Hive.openBox<UserModel>(AppConstants.userBox);
    await Hive.openBox<OfficeModel>(AppConstants.officeBox);
    await Hive.openBox<AttendanceModel>(AppConstants.attendanceBox);
    await Hive.openBox(AppConstants.settingsBox);

    // Seed Demo Data if empty
    await _seedData();
  }

  static Future<void> _seedData() async {
    final userBox = Hive.box<UserModel>(AppConstants.userBox);
    if (userBox.isEmpty) {
      await userBox.addAll([
        UserModel(
          id: '1',
          email: AppConstants.adminEmail,
          password: AppConstants.adminPassword,
          role: 'admin',
        ),
        UserModel(
          id: '2',
          email: AppConstants.employeeEmail,
          password: AppConstants.employeePassword,
          role: 'employee',
        ),
      ]);
    }
  }
}
