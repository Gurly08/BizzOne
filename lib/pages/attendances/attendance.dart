import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/attendance_model.dart';
import '../../routes/attendance_provider.dart';
import '../../routes/auth_provider.dart';
import '../../widgets/drawer.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // ignore: unused_field
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final authState = Provider.of<AuthState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Table Absensi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Calendar
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          setState(() {
                            _focusedDay = _focusedDay.subtract(
                              const Duration(days: 7),
                            );
                          });
                        },
                      ),
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedDay),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () {
                          setState(() {
                            _focusedDay = _focusedDay.add(
                              const Duration(days: 7),
                            );
                          });
                        },
                      ),
                    ],
                  ),
                ),

                // 🔸 TableCalendar (mingguan)
                TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: CalendarFormat.week, // ✅ tampil 7 hari
                  availableCalendarFormats: const {CalendarFormat.week: 'Week'},
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    _focusedDay = focusedDay;
                  },
                  headerVisible: false, // ❌ sembunyikan header bawaan
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                    ),
                    outsideDaysVisible: false,
                  ),
                ),
              ],
            ),
          ),

          // Attendance Table
          Expanded(child: _buildAttendanceTable(attendanceProvider, authState)),
        ],
      ),
    );
  }

  Widget _buildAttendanceTable(
    AttendanceProvider attendanceProvider,
    AuthState authState,
  ) {
    final selectedDate = _selectedDay ?? DateTime.now();
    final attendance = attendanceProvider.getAttendanceByDate(selectedDate);

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Absensi - ${DateFormat('dd MMM yyyy').format(selectedDate)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAttendanceRow(attendance, authState),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceRow(Attendance? attendance, AuthState authState) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // User Info Column
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authState.currentUser?.username ?? 'User',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authState.currentUser?.email ?? '',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          // Present Column
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getPresentColor(attendance),
                border: Border(right: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _getPresentText(attendance),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _getPresentTextColor(attendance),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (attendance?.checkIn != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Masuk: ${attendance!.checkIn!}',
                      style: TextStyle(
                        fontSize: 10,
                        color: _getPresentTextColor(attendance),
                      ),
                    ),
                  ],
                  if (attendance?.checkOut != null) ...[
                    Text(
                      'Pulang: ${attendance!.checkOut!}',
                      style: TextStyle(
                        fontSize: 10,
                        color: _getPresentTextColor(attendance),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Absent Column
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(12),
              color: _getAbsentColor(attendance),
              child: Center(
                child: Text(
                  _getAbsentText(attendance),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getAbsentTextColor(attendance),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for styling
  Color _getPresentColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey.shade100;
    if (attendance.isPresent) return Colors.green.shade100;
    return Colors.grey.shade100;
  }

  Color _getAbsentColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey.shade100;
    if (attendance.isAbsent) {
      switch (attendance.status) {
        case 'leave':
          return Colors.blue.shade100;
        case 'permission':
          return Colors.orange.shade100;
        case 'sick':
          return Colors.red.shade100;
        default:
          return Colors.grey.shade100;
      }
    }
    return Colors.grey.shade100;
  }

  String _getPresentText(Attendance? attendance) {
    if (attendance == null) return 'Belum\nAbsen';
    if (attendance.isPresent) return 'Hadir';
    return '-';
  }

  String _getAbsentText(Attendance? attendance) {
    if (attendance == null) return '-';
    if (attendance.isAbsent) return attendance.statusText;
    return '-';
  }

  Color _getPresentTextColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey;
    if (attendance.isPresent) return Colors.green.shade800;
    return Colors.grey;
  }

  Color _getAbsentTextColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey;
    if (attendance.isAbsent) {
      switch (attendance.status) {
        case 'leave':
          return Colors.blue.shade800;
        case 'permission':
          return Colors.orange.shade800;
        case 'sick':
          return Colors.red.shade800;
        default:
          return Colors.grey;
      }
    }
    return Colors.grey;
  }
}
