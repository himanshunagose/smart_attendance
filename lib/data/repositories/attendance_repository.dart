import 'package:hive/hive.dart';
import 'package:smart_attendance/core/constants/app_constants.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:uuid/uuid.dart';

class AttendanceRepository {
  final Box<AttendanceModel> _attendanceBox =
      Hive.box<AttendanceModel>(AppConstants.attendanceBox);

  List<AttendanceModel> getAllAttendance() {
    return _attendanceBox.values.toList();
  }

  List<AttendanceModel> getAttendanceByUserId(String userId) {
    return _attendanceBox.values.where((a) => a.userId == userId).toList();
  }

  AttendanceModel? getTodayAttendance(String userId, String date) {
    try {
      return _attendanceBox.values.firstWhere(
        (a) => a.userId == userId && a.date == date,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> punchIn(AttendanceModel attendance) async {
    final id = const Uuid().v4();
    final newAttendance = AttendanceModel(
      id: id,
      userId: attendance.userId,
      officeId: attendance.officeId,
      date: attendance.date,
      punchInTime: attendance.punchInTime,
      latitude: attendance.latitude,
      longitude: attendance.longitude,
      distanceFromOffice: attendance.distanceFromOffice,
    );
    await _attendanceBox.put(id, newAttendance);
  }

  Future<void> punchOut(String attendanceId, DateTime punchOutTime) async {
    final attendance = _attendanceBox.get(attendanceId);
    if (attendance != null) {
      final updatedAttendance = AttendanceModel(
        id: attendance.id,
        userId: attendance.userId,
        officeId: attendance.officeId,
        date: attendance.date,
        punchInTime: attendance.punchInTime,
        punchOutTime: punchOutTime,
        latitude: attendance.latitude,
        longitude: attendance.longitude,
        distanceFromOffice: attendance.distanceFromOffice,
      );
      await _attendanceBox.put(attendanceId, updatedAttendance);
    }
  }
}
