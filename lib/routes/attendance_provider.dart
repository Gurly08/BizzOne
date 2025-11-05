import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/attendance_model.dart';
import '../models/user_model.dart';
import '../routes/auth_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class AttendanceProvider with ChangeNotifier {
  late Box _attendanceBox;
  final AuthState _authState;

  AttendanceProvider(this._authState) {
    _initBox();
  }

  static Future<void> initHive() async {
    await Hive.openBox('attendances');
  }

  Future<void> _initBox() async {
    _attendanceBox = Hive.box('attendances');
  }

  // Generate unique ID for attendance record
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  // Check if user already has attendance for today
  bool hasCheckedInToday() {
    final today = DateTime.now();
    final todayKey = _getDateKey(today);

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == _authState.currentUser?.id &&
            _getDateKey(attendance.date) == todayKey) {
          return attendance.checkIn != null;
        }
      }
    }
    return false;
  }

  // Check-in method
  Future<bool> checkIn() async {
    if (hasCheckedInToday()) {
      return false; // Already checked in today
    }

    final now = DateTime.now();
    final attendance = Attendance(
      id: _generateId(),
      userId: _authState.currentUser!.id,
      date: DateTime(now.year, now.month, now.day),
      checkIn: _formatTime(now),
      status: 'present',
    );

    await _attendanceBox.put(attendance.id, attendance.toMap());
    notifyListeners();
    return true;
  }

  // Check-out method
  Future<bool> checkOut() async {
    final today = DateTime.now();
    final todayKey = _getDateKey(today);

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == _authState.currentUser?.id &&
            _getDateKey(attendance.date) == todayKey &&
            attendance.checkIn != null &&
            attendance.checkOut == null) {
          final updatedAttendance = Attendance(
            id: attendance.id,
            userId: attendance.userId,
            date: attendance.date,
            checkIn: attendance.checkIn,
            checkOut: _formatTime(DateTime.now()),
            status: attendance.status,
            notes: attendance.notes,
          );

          await _attendanceBox.put(attendance.id, updatedAttendance.toMap());
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  // Set absent with reason
  Future<bool> setAbsent(String reason, String? notes) async {
    final today = DateTime.now();
    final todayKey = _getDateKey(today);

    // Check if already has attendance for today
    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == _authState.currentUser?.id &&
            _getDateKey(attendance.date) == todayKey) {
          return false; // Already has attendance record for today
        }
      }
    }

    final attendance = Attendance(
      id: _generateId(),
      userId: _authState.currentUser!.id,
      date: DateTime(today.year, today.month, today.day),
      status: reason, // 'leave', 'permission', 'sick'
      notes: notes,
    );

    await _attendanceBox.put(attendance.id, attendance.toMap());
    notifyListeners();
    return true;
  }

  // Get attendance by date
  Attendance? getAttendanceByDate(DateTime date) {
    final dateKey = _getDateKey(date);

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == _authState.currentUser?.id &&
            _getDateKey(attendance.date) == dateKey) {
          return attendance;
        }
      }
    }
    return null;
  }

  // Get all attendances for current user
  List<Attendance> getAllAttendances() {
    final List<Attendance> attendances = [];

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == _authState.currentUser?.id) {
          attendances.add(attendance);
        }
      }
    }

    // Sort by date descending (newest first)
    attendances.sort((a, b) => b.date.compareTo(a.date));
    return attendances;
  }

  // Get monthly summary
  MonthlySummary getMonthlySummary([DateTime? month]) {
    final targetMonth = month ?? DateTime.now();
    final startDate = DateTime(targetMonth.year, targetMonth.month, 1);
    final endDate = DateTime(targetMonth.year, targetMonth.month + 1, 0);

    int presentDays = 0;
    int leaveDays = 0;
    int permissionDays = 0;
    int sickDays = 0;

    final attendances =
        getAllAttendances().where((attendance) {
          return attendance.date.isAfter(
                startDate.subtract(const Duration(days: 1)),
              ) &&
              attendance.date.isBefore(endDate.add(const Duration(days: 1)));
        }).toList();

    for (final attendance in attendances) {
      switch (attendance.status) {
        case 'present':
          presentDays++;
          break;
        case 'leave':
          leaveDays++;
          break;
        case 'permission':
          permissionDays++;
          break;
        case 'sick':
          sickDays++;
          break;
      }
    }

    final totalDays = endDate.day;
    final absentDays = leaveDays + permissionDays + sickDays;

    return MonthlySummary(
      totalDays: totalDays,
      presentDays: presentDays,
      absentDays: absentDays,
      leaveDays: leaveDays,
      permissionDays: permissionDays,
      sickDays: sickDays,
    );
  }

  // Get today's attendance
  Attendance? getTodayAttendance() {
    return getAttendanceByDate(DateTime.now());
  }

  // Get all attendances for ALL users (Admin only)
  List<Attendance> getAllAttendancesForAdmin() {
    final List<Attendance> attendances = [];

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        attendances.add(attendance);
      }
    }

    // Sort by date descending (newest first)
    attendances.sort((a, b) => b.date.compareTo(a.date));
    return attendances;
  }

  // Get attendance by date for specific user (Admin only)
  Attendance? getAttendanceByDateForUser(DateTime date, String userId) {
    final dateKey = _getDateKey(date);

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        if (attendance.userId == userId &&
            _getDateKey(attendance.date) == dateKey) {
          return attendance;
        }
      }
    }
    return null;
  }

  // Get all users who have attendance records (Admin only)
  Set<String> getUsersWithAttendance() {
    final Set<String> userIds = {};

    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(
          Map<String, dynamic>.from(attendanceMap),
        );
        userIds.add(attendance.userId);
      }
    }
    return userIds;
  }

  // ✅ FITUR BARU: Admin Manual Checkout
  Future<bool> adminCheckoutUser(String userId, DateTime date) async {
    final dateKey = _getDateKey(date);
    
    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(Map<String, dynamic>.from(attendanceMap));
        if (attendance.userId == userId && 
            _getDateKey(attendance.date) == dateKey &&
            attendance.checkIn != null &&
            attendance.checkOut == null) {
          
          final now = DateTime.now();
          final updatedAttendance = attendance.copyWith(
            checkOut: _formatTime(now),
            isManualCheckout: true,
            manualCheckoutBy: _authState.currentUser?.username ?? 'Admin',
            manualCheckoutTime: _formatTime(now),
          );
          
          await _attendanceBox.put(attendance.id, updatedAttendance.toMap());
          notifyListeners();
          return true;
        }
      }
    }
    return false;
  }

  // ✅ FITUR BARU: Get Attendances by Date Range
  List<Attendance> getAttendancesByDateRange(DateTime startDate, DateTime endDate) {
    final List<Attendance> attendances = [];
    
    for (var key in _attendanceBox.keys) {
      final attendanceMap = _attendanceBox.get(key);
      if (attendanceMap is Map) {
        final attendance = Attendance.fromMap(Map<String, dynamic>.from(attendanceMap));
        if (!attendance.date.isBefore(startDate) && !attendance.date.isAfter(endDate)) {
          attendances.add(attendance);
        }
      }
    }
    
    // Sort by date and user ID
    attendances.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      return a.userId.compareTo(b.userId);
    });
    
    return attendances;
  }

  // ✅ FITUR BARU: Export to PDF
  Future<void> exportAttendanceToPdf({
    required bool isMonthly,
    DateTime? selectedDate,
    required List<User> allUsers,
  }) async {
    try {
      final DateTime startDate;
      final DateTime endDate;
      final String fileName;

      if (isMonthly) {
        // Export bulanan
        final targetDate = selectedDate ?? DateTime.now();
        startDate = DateTime(targetDate.year, targetDate.month, 1);
        endDate = DateTime(targetDate.year, targetDate.month + 1, 0);
        fileName = 'absensi_${DateFormat('MMMyyyy').format(targetDate)}.pdf';
      } else {
        // Export harian
        final targetDate = selectedDate ?? DateTime.now();
        startDate = targetDate;
        endDate = targetDate;
        fileName = 'absensi_${DateFormat('ddMMyyyy').format(targetDate)}.pdf';
      }

      // Get attendances for the period
      final attendances = getAttendancesByDateRange(startDate, endDate);
      
      // Create PDF
      final pdf = pw.Document();
      
      // Add header
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Center(
                  child: pw.Text(
                    'LAPORAN ABSENSI',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Periode: ${DateFormat('dd MMM yyyy').format(startDate)}${isMonthly ? ' - ${DateFormat('dd MMM yyyy').format(endDate)}' : ''}',
                  style: pw.TextStyle(fontSize: 12),
                ),
                pw.Text(
                  'Dibuat pada: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 20),
                
                // Table
                _buildPdfTable(attendances, allUsers),
                
                // Footer
                pw.SizedBox(height: 30),
                pw.Text(
                  'Total Data: ${attendances.length}',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],
            );
          },
        ),
      );

      // Save PDF file
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      // Open the file
      await OpenFilex.open(file.path);

    } catch (e) {
      print('Error exporting PDF: $e');
      rethrow;
    }
  }

  // Helper method untuk build PDF table
  pw.Widget _buildPdfTable(List<Attendance> attendances, List<User> allUsers) {
    final headers = ['No', 'Nama', 'Email', 'Tanggal', 'Jam Masuk', 'Jam Keluar', 'Status', 'Keterangan'];
    
    return pw.Table(
      border: pw.TableBorder.all(),
      columnWidths: {
        0: pw.FlexColumnWidth(0.5),
        1: pw.FlexColumnWidth(1.5),
        2: pw.FlexColumnWidth(2.0),
        3: pw.FlexColumnWidth(1.0),
        4: pw.FlexColumnWidth(0.8),
        5: pw.FlexColumnWidth(0.8),
        6: pw.FlexColumnWidth(1.0),
        7: pw.FlexColumnWidth(1.5),
      },
      children: [
        // Header row
        pw.TableRow(
          children: headers.map((header) => 
            pw.Container(
              padding: pw.EdgeInsets.all(6),
              child: pw.Text(
                header,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 8,
                ),
              ),
            )
          ).toList(),
        ),
        
        // Data rows
        for (int i = 0; i < attendances.length; i++)
          _buildPdfTableRow(i + 1, attendances[i], allUsers),
      ],
    );
  }

  pw.TableRow _buildPdfTableRow(int index, Attendance attendance, List<User> allUsers) {
    final user = allUsers.firstWhere(
      (user) => user.id == attendance.userId,
      orElse: () => User(
        id: '',
        username: 'Unknown User',
        email: 'No Email',
        password: '',
        age: 0,
        gender: '',
        createdAt: '',
        updatedAt: '',
        role: 'user',
      ),
    );

    return pw.TableRow(
      children: [
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            index.toString(),
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            user.username,
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            user.email,
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            DateFormat('dd MMM yyyy').format(attendance.date),
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            attendance.checkIn ?? '-',
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            attendance.displayCheckOut,
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            attendance.statusText,
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
        pw.Container(
          padding: pw.EdgeInsets.all(4),
          child: pw.Text(
            attendance.isManualCheckout 
              ? 'Manual checkout oleh ${attendance.manualCheckoutBy}'
              : (attendance.notes ?? '-'),
            style: pw.TextStyle(fontSize: 7),
          ),
        ),
      ],
    );
  }

  // ✅ HELPER METHODS - HANYA SATU KALI DIPINDAHKAN KE BAWAH
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}