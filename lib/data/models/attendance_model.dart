import 'package:hive/hive.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 2)
class AttendanceModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String officeId;

  @HiveField(3)
  final String date; // YYYY-MM-DD

  @HiveField(4)
  final DateTime punchInTime;

  @HiveField(5)
  final DateTime? punchOutTime;

  @HiveField(6)
  final double latitude;

  @HiveField(7)
  final double longitude;

  @HiveField(8)
  final double? distanceFromOffice;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.officeId,
    required this.date,
    required this.punchInTime,
    this.punchOutTime,
    required this.latitude,
    required this.longitude,
    this.distanceFromOffice,
  });
}
