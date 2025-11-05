import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ignore: unused_import
import 'package:intl/intl.dart';
import '../models/attendance_model.dart';
import '../routes/attendance_provider.dart';
import '../routes/auth_provider.dart';
import '../widgets/drawer.dart';
import '../widgets/profile_image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = Provider.of<AuthState>(context);
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final todayAttendance = attendanceProvider.getTodayAttendance();
    final monthlySummary = attendanceProvider.getMonthlySummary();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Absensi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Card
            _buildProfileCard(authState,todayAttendance),
            const SizedBox(height: 20),

            // Check-in/Check-out Buttons
            _buildAttendanceButtons(attendanceProvider, todayAttendance),
            const SizedBox(height: 20),

            // Monthly Summary
            _buildMonthlySummary(monthlySummary),
            const SizedBox(height: 20),

            // Set Absent Buttons
            _buildAbsentButtons(attendanceProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(AuthState authState, Attendance? todayAttendance) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Profile Image
            ProfileImagePicker(
              currentImagePath: authState.currentUser?.profileImagePath,
              userId: authState.currentUser?.id ?? 'profile',
              onImageSelected: (imagePath) async {
                final updatedUser = authState.currentUser!.copyWith(profileImagePath: imagePath);
                authState.updateCurrentUser(updatedUser);
              },
              size: 70,
            ),
            const SizedBox(width: 16),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status Hari Ini',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  //container status attendance
                  Container(
                    width: 180,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(todayAttendance),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.start,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5, 
                      runSpacing: 2,
                      children: [
                        Text(
                          _getStatusText(todayAttendance),
                          style: TextStyle(
                            color: _getStatusTextColor(todayAttendance),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (todayAttendance?.checkIn != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Check-in: ${todayAttendance!.checkIn!}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                        if (todayAttendance?.checkOut != null) ...[
                          Text(
                            'Check-out: ${todayAttendance!.checkOut!}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    authState.currentUser?.username ?? 'User',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authState.currentUser?.email ?? '',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Age: ${authState.currentUser?.age ?? 0} | ${authState.currentUser?.gender ?? ''}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceButtons(AttendanceProvider attendanceProvider, Attendance? todayAttendance) {
    final hasCheckedIn = todayAttendance?.checkIn != null;
    final hasCheckedOut = todayAttendance?.checkOut != null;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Absensi Hari Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Check-in Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: hasCheckedIn
                        ? null
                        : () async {
                            final success = await attendanceProvider.checkIn();
                            if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Check-in berhasil!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Anda sudah check-in hari ini!'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('CHECK-IN'),
                  ),
                ),
                const SizedBox(width: 12),

                // Check-out Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: (hasCheckedIn && !hasCheckedOut)
                        ? () async {
                            final success = await attendanceProvider.checkOut();
                            if (success && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Check-out berhasil!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Gagal check-out!'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('CHECK-OUT'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlySummary(MonthlySummary summary) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ringkasan Bulan Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem('Total Hari', summary.totalDays.toString(), Colors.blue),
                _buildSummaryItem('Masuk', summary.presentDays.toString(), Colors.green),
                _buildSummaryItem('Tidak Masuk', summary.absentDays.toString(), Colors.red),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailItem('Cuti', summary.leaveDays.toString(), Colors.blue),
                _buildDetailItem('Izin', summary.permissionDays.toString(), Colors.orange),
                _buildDetailItem('Sakit', summary.sickDays.toString(), Colors.red),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: summary.attendancePercentage / 100,
              backgroundColor: Colors.grey.shade300,
              color: Colors.green,
            ),
            const SizedBox(height: 4),
            Text(
              'Kehadiran: ${summary.attendancePercentage.toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbsentButtons(AttendanceProvider attendanceProvider) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Izin / Tidak Masuk',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Jika tidak masuk kerja, pilih alasan:',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildAbsentButton('Cuti', 'leave', Colors.blue, attendanceProvider),
                _buildAbsentButton('Izin', 'permission', Colors.orange, attendanceProvider),
                _buildAbsentButton('Sakit', 'sick', Colors.red, attendanceProvider),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildAbsentButton(String text, String reason, Color color, AttendanceProvider provider) {
    return ElevatedButton(
      onPressed: () {
        _showAbsentDialog(reason, text, color, provider);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.1),
        foregroundColor: color,
        elevation: 0,
      ),
      child: Text(text),
    );
  }

  void _showAbsentDialog(String reason, String title, Color color, AttendanceProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Konfirmasi $title'),
        content: Text('Apakah Anda yakin ingin mengajukan $title untuk hari ini?'), // DIUBAH DARI CONST
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.setAbsent(reason, null);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$title berhasil diajukan!'),
                    backgroundColor: color,
                  ),
                );
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal mengajukan! Anda sudah memiliki absensi hari ini.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: color),
            child: const Text('Ya, Ajukan'),
          ),
        ],
      ),
    );
  }

  // Helper methods for status
  Color _getStatusColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey.shade300;
    if (attendance.isPresent) return Colors.green.shade100;
    switch (attendance.status) {
      case 'leave':
        return Colors.blue.shade100;
      case 'permission':
        return Colors.orange.shade100;
      case 'sick':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade300;
    }
  }

  Color _getStatusTextColor(Attendance? attendance) {
    if (attendance == null) return Colors.grey;
    if (attendance.isPresent) return Colors.green.shade800;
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

  String _getStatusText(Attendance? attendance) {
    if (attendance == null) return 'Belum Absen';
    if (attendance.isPresent) return 'Hadir';
    return attendance.statusText;
  }
}