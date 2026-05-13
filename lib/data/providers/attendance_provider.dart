import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/models/user_model.dart';
import 'package:smart_attendance/data/repositories/attendance_repository.dart';
import 'package:smart_attendance/data/repositories/auth_repository.dart';
import 'package:smart_attendance/data/repositories/office_repository.dart';

class AttendanceProvider with ChangeNotifier {
  final AttendanceRepository _attendanceRepository = AttendanceRepository();
  final AuthRepository _authRepository = AuthRepository();
  final OfficeRepository _officeRepository = OfficeRepository();

  List<AttendanceModel> _allAttendance = [];
  List<AttendanceModel> _userAttendance = [];
  AttendanceModel? _todayAttendance;
  bool _isLoading = false;

  Map<String, UserModel> _userMap = {};
  Map<String, OfficeModel> _officeMap = {};

  List<AttendanceModel> get allAttendance => _allAttendance;
  List<AttendanceModel> get userAttendance => _userAttendance;
  AttendanceModel? get todayAttendance => _todayAttendance;
  bool get isLoading => _isLoading;

  void _loadLookups() {
    final users = _authRepository.getAllUsers();
    final offices = _officeRepository.getAllOffices();
    _userMap = {for (var u in users) u.id: u};
    _officeMap = {for (var o in offices) o.id: o};
  }

  UserModel? getUser(String userId) => _userMap[userId];
  OfficeModel? getOffice(String officeId) => _officeMap[officeId];

  void fetchAllAttendance() {
    _isLoading = true;
    _loadLookups();
    _allAttendance = _attendanceRepository.getAllAttendance();
    _allAttendance.sort((a, b) => b.punchInTime.compareTo(a.punchInTime));
    _isLoading = false;
    notifyListeners();
  }

  void fetchUserAttendance(String userId) {
    _isLoading = true;
    _userAttendance = _attendanceRepository.getAttendanceByUserId(userId);
    _userAttendance.sort((a, b) => b.punchInTime.compareTo(a.punchInTime));
    
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _todayAttendance = _attendanceRepository.getTodayAttendance(userId, today);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> punchIn(AttendanceModel attendance) async {
    await _attendanceRepository.punchIn(attendance);
    fetchUserAttendance(attendance.userId);
  }

  Future<void> punchOut(String attendanceId, String userId) async {
    await _attendanceRepository.punchOut(attendanceId, DateTime.now());
    fetchUserAttendance(userId);
  }
}
