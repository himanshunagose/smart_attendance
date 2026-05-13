import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/theme/app_theme.dart';
import 'package:smart_attendance/core/widgets/custom_card.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:smart_attendance/data/models/user_model.dart';
import 'package:smart_attendance/screens/admin/widgets/detailed_attendance_card.dart';

class EmployeeGroupView extends StatelessWidget {
  final List<AttendanceModel> attendanceList;
  final List<UserModel> employees;
  final Map<String, List<AttendanceModel>> groupedAttendance;

  const EmployeeGroupView({
    super.key,
    required this.attendanceList,
    required this.employees,
    required this.groupedAttendance,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: employees.length,
      itemBuilder: (context, index) {
        final employee = employees[index];
        final records = groupedAttendance[employee.id] ?? [];
        final presentDays = records.where((r) => r.punchOutTime != null).length;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,
            leading: CircleAvatar(
              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
              child: const Icon(Icons.person, color: AppTheme.primaryColor),
            ),
            title: Text(
              employee.email.split('@')[0].toUpperCase(),
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "Present: $presentDays days | Records: ${records.length}",
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
            ),
            children: [
              if (records.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text("No records found"),
                )
              else
                ...records.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: DetailedAttendanceCard(attendance: r),
                )),
            ],
          ),
        );
      },
    );
  }
}
