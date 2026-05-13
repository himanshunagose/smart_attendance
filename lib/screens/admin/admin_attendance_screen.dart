import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_attendance/core/widgets/attendance_tile.dart';
import 'package:smart_attendance/core/widgets/empty_state_widget.dart';
import 'package:smart_attendance/core/widgets/gradient_app_bar.dart';
import 'package:smart_attendance/core/widgets/loading_indicator.dart';
import 'package:smart_attendance/data/providers/attendance_provider.dart';

import 'package:smart_attendance/data/providers/office_provider.dart';
import 'package:smart_attendance/screens/admin/widgets/detailed_attendance_card.dart';
import 'package:smart_attendance/screens/admin/widgets/employee_group_view.dart';
import 'package:smart_attendance/screens/admin/widgets/office_group_view.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/attendance_model.dart';
import '../../data/models/user_model.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

enum AttendanceViewType { list, employee, office }

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  String _searchQuery = '';
  DateTime? _selectedDate;
  AttendanceViewType _viewType = AttendanceViewType.list;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AttendanceProvider>(context, listen: false).fetchAllAttendance();
      Provider.of<OfficeProvider>(context, listen: false).fetchOffices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Attendance Module',
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (date != null) setState(() => _selectedDate = date);
            },
          ),
          PopupMenuButton<AttendanceViewType>(
            icon: const Icon(Icons.grid_view),
            onSelected: (type) => setState(() => _viewType = type),
            itemBuilder: (context) => [
              const PopupMenuItem(value: AttendanceViewType.list, child: Text('List View')),
              const PopupMenuItem(value: AttendanceViewType.employee, child: Text('Employee Group')),
              const PopupMenuItem(value: AttendanceViewType.office, child: Text('Office Group')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: Consumer2<AttendanceProvider, OfficeProvider>(
              builder: (context, provider, officeProvider, _) {
                if (provider.isLoading) return const LoadingIndicator();

                var filteredList = _getFilteredList(provider);

                if (filteredList.isEmpty) {
                  return const EmptyStateWidget(
                    title: 'No Records Found',
                    subtitle: 'Try adjusting your search or filters.',
                    icon: Icons.search_off,
                  );
                }

                switch (_viewType) {
                  case AttendanceViewType.employee:
                    final employees = provider.allAttendance.map((a) => a.userId).toSet().map((id) => provider.getUser(id)).whereType<UserModel>().toList();
                    final grouped = <String, List<AttendanceModel>>{};
                    for (var a in filteredList) {
                      grouped.putIfAbsent(a.userId, () => []).add(a);
                    }
                    return EmployeeGroupView(
                      attendanceList: filteredList,
                      employees: employees,
                      groupedAttendance: grouped,
                    );
                  case AttendanceViewType.office:
                    return OfficeGroupView(
                      offices: officeProvider.offices,
                      attendanceList: filteredList,
                    );
                  case AttendanceViewType.list:
                  default:
                    return ListView.builder(
                      padding: const EdgeInsets.all(24),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final attendance = filteredList[index];
                        return DetailedAttendanceCard(
                          attendance: attendance,
                          user: provider.getUser(attendance.userId),
                          office: provider.getOffice(attendance.officeId),
                        );
                      },
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Search by employee email...',
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              fillColor: Colors.grey[50],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', null),
                const SizedBox(width: 8),
                _buildFilterChip('Present', 'present'),
                const SizedBox(width: 8),
                _buildFilterChip('Outside', 'outside'),
                const SizedBox(width: 8),
                _buildFilterChip('Incomplete', 'incomplete'),
                if (_selectedDate != null) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(DateFormat('MMM dd').format(_selectedDate!)),
                    onDeleted: () => setState(() => _selectedDate = null),
                    deleteIcon: const Icon(Icons.close, size: 14),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? status) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) => setState(() => _selectedStatus = status),
      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryColor,
      labelStyle: GoogleFonts.poppins(
        fontSize: 12,
        color: isSelected ? AppTheme.primaryColor : Colors.grey[600],
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  List<AttendanceModel> _getFilteredList(AttendanceProvider provider) {
    var list = provider.allAttendance;

    if (_selectedDate != null) {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
      list = list.where((a) => a.date == dateStr).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((a) {
        final user = provider.getUser(a.userId);
        return user?.email.toLowerCase().contains(_searchQuery) ?? false;
      }).toList();
    }

    if (_selectedStatus != null) {
      list = list.where((a) {
        final office = provider.getOffice(a.officeId);
        final bool isInside = (a.distanceFromOffice ?? 0) <= (office?.radius ?? 100);
        final bool isCompleted = a.punchOutTime != null;

        if (_selectedStatus == 'present') return isInside && isCompleted;
        if (_selectedStatus == 'outside') return !isInside;
        if (_selectedStatus == 'incomplete') return isInside && !isCompleted;
        return true;
      }).toList();
    }

    return list;
  }
}
