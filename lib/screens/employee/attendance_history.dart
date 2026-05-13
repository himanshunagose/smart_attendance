import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_attendance/core/widgets/attendance_tile.dart';
import 'package:smart_attendance/core/widgets/empty_state_widget.dart';
import 'package:smart_attendance/core/widgets/gradient_app_bar.dart';
import 'package:smart_attendance/core/widgets/loading_indicator.dart';
import 'package:smart_attendance/data/providers/attendance_provider.dart';
import 'package:smart_attendance/data/providers/auth_provider.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = Provider.of<AuthProvider>(context, listen: false).user!.id;
      Provider.of<AttendanceProvider>(context, listen: false).fetchUserAttendance(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Attendance History'),
      body: Consumer<AttendanceProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingIndicator();
          }

          if (provider.userAttendance.isEmpty) {
            return const EmptyStateWidget(
              title: 'No Records Found',
              subtitle: 'You haven\'t recorded any attendance yet.',
              icon: Icons.history_toggle_off,
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final userId = Provider.of<AuthProvider>(context, listen: false).user!.id;
              provider.fetchUserAttendance(userId);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: provider.userAttendance.length,
              itemBuilder: (context, index) {
                return AttendanceTile(attendance: provider.userAttendance[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
