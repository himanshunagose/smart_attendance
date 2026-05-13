import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/theme/app_theme.dart';
import 'package:smart_attendance/core/utils/location_service.dart';
import 'package:smart_attendance/core/widgets/custom_button.dart';
import 'package:smart_attendance/core/widgets/custom_card.dart';
import 'package:smart_attendance/core/widgets/gradient_app_bar.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:smart_attendance/data/providers/auth_provider.dart';
import 'package:smart_attendance/data/providers/attendance_provider.dart';
import 'package:smart_attendance/data/providers/office_provider.dart';

class EmployeeDashboard extends StatefulWidget {
  const EmployeeDashboard({super.key});

  @override
  State<EmployeeDashboard> createState() => _EmployeeDashboardState();
}

class _EmployeeDashboardState extends State<EmployeeDashboard> {
  late Timer _timer;
  String _currentTime = '';
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) => _updateTime());
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = Provider.of<AuthProvider>(context, listen: false).user!.id;
      Provider.of<AttendanceProvider>(context, listen: false).fetchUserAttendance(userId);
      Provider.of<OfficeProvider>(context, listen: false).fetchOffices();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = DateFormat('hh:mm:ss a').format(now);
      _currentDate = DateFormat('EEEE, MMM dd, yyyy').format(now);
    });
  }

  Future<void> _punchAction(bool isPunchIn) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final attendance = Provider.of<AttendanceProvider>(context, listen: false);
    final officeProvider = Provider.of<OfficeProvider>(context, listen: false);

    if (officeProvider.offices.isEmpty) {
      _showSnackBar('No offices configured by admin', Colors.red);
      return;
    }

    try {
      final position = await LocationService.getCurrentLocation();
      if (position == null) return;

      bool inRange = false;
      String officeId = '';
      double punchDistance = 0;

      for (var office in officeProvider.offices) {
        double distance = LocationService.calculateDistance(
          position.latitude,
          position.longitude,
          office.latitude,
          office.longitude,
        );

        if (distance <= office.radius) {
          inRange = true;
          officeId = office.id;
          punchDistance = distance;
          break;
        }
      }

      if (!inRange) {
        _showSnackBar('You are outside office range', Colors.red);
        return;
      }

      if (isPunchIn) {
        final newAttendance = AttendanceModel(
          id: '', // Generated in repository
          userId: auth.user!.id,
          officeId: officeId,
          date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          punchInTime: DateTime.now(),
          latitude: position.latitude,
          longitude: position.longitude,
          distanceFromOffice: punchDistance,
        );
        await attendance.punchIn(newAttendance);
        _showSnackBar('Punched In Successfully!', Colors.green);
      } else {
        if (attendance.todayAttendance == null) return;
        await attendance.punchOut(attendance.todayAttendance!.id, auth.user!.id);
        _showSnackBar('Punched Out Successfully!', Colors.green);
      }
    } catch (e) {
      _showSnackBar(e.toString(), Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Employee Dashboard',
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Consumer<AttendanceProvider>(
        builder: (context, attendance, _) {
          final bool hasPunchedIn = attendance.todayAttendance != null;
          final bool hasPunchedOut = attendance.todayAttendance?.punchOutTime != null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildTimeCard(),
                const SizedBox(height: 24),
                _buildStatusCard(hasPunchedIn, hasPunchedOut),
                const SizedBox(height: 32),
                if (!hasPunchedOut)
                  CustomButton(
                    text: hasPunchedIn ? 'Punch Out' : 'Punch In',
                    icon: hasPunchedIn ? Icons.logout : Icons.login,
                    color: hasPunchedIn ? Colors.orange : AppTheme.successColor,
                    onPressed: () => _punchAction(!hasPunchedIn),
                  ),
                if (hasPunchedOut)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, color: AppTheme.successColor),
                        const SizedBox(width: 8),
                        Text(
                          'Attendance Completed for Today',
                          style: GoogleFonts.poppins(
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
                _buildQuickActions(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeCard() {
    return CustomCard(
      color: AppTheme.primaryColor,
      child: Column(
        children: [
          Text(
            _currentDate,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            _currentTime,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(bool hasPunchedIn, bool hasPunchedOut) {
    return CustomCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem(
            'Check In',
            hasPunchedIn 
              ? DateFormat('hh:mm a').format(Provider.of<AttendanceProvider>(context).todayAttendance!.punchInTime)
              : '--:--',
            Icons.login,
            hasPunchedIn ? AppTheme.successColor : Colors.grey,
          ),
          Container(height: 40, width: 1, color: Colors.grey[200]),
          _buildStatusItem(
            'Check Out',
            hasPunchedOut
              ? DateFormat('hh:mm a').format(Provider.of<AttendanceProvider>(context).todayAttendance!.punchOutTime!)
              : '--:--',
            Icons.logout,
            hasPunchedOut ? Colors.orange : Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String title, String time, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 8),
        Text(
          title,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
        ),
        Text(
          time,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'History',
                Icons.history,
                Colors.blue,
                () => Navigator.pushNamed(context, '/attendance-history'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionCard(
                'Profile',
                Icons.person_outline,
                Colors.purple,
                () {}, // Future implementation
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
