import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/theme/app_theme.dart';
import 'package:smart_attendance/core/widgets/custom_card.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';

class AttendanceTile extends StatelessWidget {
  final AttendanceModel attendance;

  const AttendanceTile({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = attendance.punchOutTime != null;
    final String punchInStr = DateFormat('hh:mm a').format(attendance.punchInTime);
    final String punchOutStr = isCompleted
        ? DateFormat('hh:mm a').format(attendance.punchOutTime!)
        : '--:--';
    final String dateStr = DateFormat('MMM dd, yyyy').format(
      DateFormat('yyyy-MM-dd').parse(attendance.date),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CustomCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: (isCompleted ? AppTheme.successColor : Colors.orange)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle_outline : Icons.access_time,
                color: isCompleted ? AppTheme.successColor : Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateStr,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    isCompleted ? 'Shift Completed' : 'Punch In Only',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$punchInStr - $punchOutStr',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isCompleted ? AppTheme.successColor : Colors.orange)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCompleted ? 'COMPLETED' : 'INCOMPLETE',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isCompleted ? AppTheme.successColor : Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
