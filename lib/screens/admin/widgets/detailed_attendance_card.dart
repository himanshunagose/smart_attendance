import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/theme/app_theme.dart';
import 'package:smart_attendance/core/widgets/custom_card.dart';
import 'package:smart_attendance/data/models/attendance_model.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/models/user_model.dart';

class DetailedAttendanceCard extends StatefulWidget {
  final AttendanceModel attendance;
  final UserModel? user;
  final OfficeModel? office;

  const DetailedAttendanceCard({
    super.key,
    required this.attendance,
    this.user,
    this.office,
  });

  @override
  State<DetailedAttendanceCard> createState() => _DetailedAttendanceCardState();
}

class _DetailedAttendanceCardState extends State<DetailedAttendanceCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = widget.attendance.punchOutTime != null;
    final bool isInside = (widget.attendance.distanceFromOffice ?? 0) <= (widget.office?.radius ?? 100);
    
    String duration = '--';
    if (isCompleted) {
      final diff = widget.attendance.punchOutTime!.difference(widget.attendance.punchInTime);
      duration = "${diff.inHours}h ${diff.inMinutes.remainder(60)}m";
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      child: CustomCard(
        padding: EdgeInsets.zero,
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildProfileImage(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user?.email.split('@')[0].toUpperCase() ?? 'UNKNOWN USER',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          widget.office?.name ?? 'Unknown Office',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(isCompleted, isInside),
                ],
              ),
            ),
            _buildMainInfo(isCompleted),
            if (_isExpanded) _buildExpandedDetails(isInside, duration),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person, color: AppTheme.primaryColor),
    );
  }

  Widget _buildStatusBadge(bool isCompleted, bool isInside) {
    Color color = isInside ? AppTheme.successColor : Colors.red;
    if (!isCompleted) color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        isInside ? (isCompleted ? 'PRESENT' : 'INCOMPLETE') : 'OUTSIDE RANGE',
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildMainInfo(bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoItem(
            'Punch In',
            DateFormat('hh:mm a').format(widget.attendance.punchInTime),
            Icons.login,
          ),
          _buildInfoItem(
            'Punch Out',
            isCompleted ? DateFormat('hh:mm a').format(widget.attendance.punchOutTime!) : '--:--',
            Icons.logout,
          ),
          _buildInfoItem(
            'Date',
            DateFormat('MMM dd').format(DateFormat('yyyy-MM-dd').parse(widget.attendance.date)),
            Icons.calendar_today,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildExpandedDetails(bool isInside, String duration) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 8),
          _buildDetailRow(Icons.pin_drop_outlined, 'Distance from Office', "${widget.attendance.distanceFromOffice?.toStringAsFixed(1) ?? '0'} meters"),
          _buildDetailRow(Icons.timer_outlined, 'Total Duration', duration),
          _buildDetailRow(Icons.map_outlined, 'Coordinates', "${widget.attendance.latitude.toStringAsFixed(4)}, ${widget.attendance.longitude.toStringAsFixed(4)}"),
          const SizedBox(height: 16),
          _buildMiniMap(),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryColor),
          const SizedBox(width: 8),
          Text("$label: ", style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700])),
          Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildMiniMap() {
    if (widget.office == null) return const SizedBox();

    final LatLng punchPos = LatLng(widget.attendance.latitude, widget.attendance.longitude);
    final LatLng officePos = LatLng(widget.office!.latitude, widget.office!.longitude);

    return Container(
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: GoogleMap(
          initialCameraPosition: CameraPosition(target: officePos, zoom: 15),
          liteModeEnabled: true, // Optimized for lists
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          myLocationButtonEnabled: false,
          circles: {
            Circle(
              circleId: const CircleId('range'),
              center: officePos,
              radius: widget.office!.radius,
              fillColor: AppTheme.primaryColor.withOpacity(0.1),
              strokeColor: AppTheme.primaryColor,
              strokeWidth: 1,
            ),
          },
          markers: {
            Marker(
              markerId: const MarkerId('punch'),
              position: punchPos,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
            ),
            Marker(
              markerId: const MarkerId('office'),
              position: officePos,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
            ),
          },
        ),
      ),
    );
  }
}
