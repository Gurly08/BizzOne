import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/attendance_model.dart';
import '../models/user_model.dart';
import '../routes/attendance_provider.dart';
import '../routes/user_provider.dart';
import '../routes/auth_provider.dart';
import '../widgets/drawer.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  // ignore: unused_field
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedUserId;

  // ✅ TAMBAHKAN: GlobalKey untuk ScaffoldMessenger
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  // ✅ TAMBAHKAN: Variabel untuk search
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;
  List<User> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final userProvider = context.read<UserManagementState>();
    final allUsers = userProvider.getAllUsers();
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      if (query.isEmpty) {
        _filteredUsers = allUsers;
        _showSearchResults = false;
      } else {
        _filteredUsers = allUsers.where((user) {
          return user.username.toLowerCase().contains(query) ||
              user.email.toLowerCase().contains(query);
        }).toList();
        _showSearchResults = true;
      }
    });
  }

  void _selectUser(User user) {
    setState(() {
      _selectedUserId = user.id;
      _searchController.text = '${user.username} (${user.email})';
      _showSearchResults = false;
    });
    // Unfocus untuk menutup keyboard
    _searchFocusNode.unfocus();
  }

  void _clearSelection() {
    setState(() {
      _selectedUserId = null;
      _searchController.clear();
      _showSearchResults = false;
    });
  }

  // ✅ FITUR BARU: Show Export Options Dialog - SUDAH DIPERBAIKI
  void _showExportDialog(
    BuildContext context,
    AttendanceProvider attendanceProvider,
    UserManagementState userProvider,
  ) {
    // Simpan root context sebelum membuka dialog
    final rootContext = context;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export Absensi'),
        content: const Text('Pilih jenis export yang diinginkan:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Tutup dialog
              _exportDailyAttendance(rootContext, attendanceProvider, userProvider);
            },
            child: const Text('Harian (PDF)'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Tutup dialog
              _exportMonthlyAttendance(rootContext, attendanceProvider, userProvider);
            },
            child: const Text('Bulanan (PDF)'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  // ✅ FITUR BARU: Export Daily Attendance - SUDAH DIPERBAIKI
  Future<void> _exportDailyAttendance(
    BuildContext rootContext, // Gunakan root context yang disimpan
    AttendanceProvider attendanceProvider,
    UserManagementState userProvider,
  ) async {
    final DateTime? pickedDate = await showDatePicker(
      context: rootContext, // Gunakan root context
      initialDate: _selectedDay ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      try {
        final allUsers = userProvider.getAllUsers();
        await attendanceProvider.exportAttendanceToPdf(
          isMonthly: false,
          selectedDate: pickedDate,
          allUsers: allUsers,
        );

        // ✅ GUNAKAN rootContext UNTUK SNACKBAR
        ScaffoldMessenger.of(rootContext).showSnackBar(
          SnackBar(
            content: Text(
              'PDF harian berhasil dibuat untuk tanggal ${DateFormat('dd/MM/yyyy').format(pickedDate)}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } catch (e) {
        // ✅ GUNAKAN rootContext UNTUK SNACKBAR ERROR
        ScaffoldMessenger.of(rootContext).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ✅ FITUR BARU: Export Monthly Attendance - SUDAH DIPERBAIKI
  Future<void> _exportMonthlyAttendance(
    BuildContext rootContext, // Gunakan root context yang disimpan
    AttendanceProvider attendanceProvider,
    UserManagementState userProvider,
  ) async {
    final DateTime? pickedDate = await showDatePicker(
      context: rootContext, // Gunakan root context
      initialDate: _selectedDay ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.input,
      helpText: 'Pilih Bulan dan Tahun',
      fieldLabelText: 'Bulan/Tahun',
    );

    if (pickedDate != null) {
      try {
        final allUsers = userProvider.getAllUsers();
        await attendanceProvider.exportAttendanceToPdf(
          isMonthly: true,
          selectedDate: pickedDate,
          allUsers: allUsers,
        );

        // ✅ GUNAKAN rootContext UNTUK SNACKBAR
        ScaffoldMessenger.of(rootContext).showSnackBar(
          SnackBar(
            content: Text(
              'PDF bulanan berhasil dibuat untuk ${DateFormat('MMMM yyyy').format(pickedDate)}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } catch (e) {
        // ✅ GUNAKAN rootContext UNTUK SNACKBAR ERROR
        ScaffoldMessenger.of(rootContext).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // ✅ FITUR BARU: Show Manual Checkout Confirmation - SUDAH DIPERBAIKI
  void _showManualCheckoutDialog(
    BuildContext context,
    AttendanceProvider attendanceProvider,
    String userId,
    DateTime date,
    String userName,
  ) {
    // Simpan root context sebelum membuka dialog
    final rootContext = context;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Checkout Manual'),
        content: Text(
          'Apakah Anda yakin ingin menandai bahwa $userName sudah checkout hari ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // Tutup dialog
              final success = await attendanceProvider.adminCheckoutUser(
                userId,
                date,
              );

              // ✅ GUNAKAN rootContext UNTUK SNACKBAR
              if (success) {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(
                    content: Text('Checkout manual berhasil untuk $userName'),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 3),
                  ),
                );
              } else {
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal melakukan checkout manual'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Ya, Checkout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final attendanceProvider = Provider.of<AttendanceProvider>(context);
    final userProvider = Provider.of<UserManagementState>(context);
    // ignore: unused_local_variable
    final authState = Provider.of<AuthState>(context);

    final allUsers = userProvider.getAllUsers();
    final allAttendances = attendanceProvider.getAllAttendancesForAdmin();

    // Initialize filtered users if empty
    if (_filteredUsers.isEmpty && allUsers.isNotEmpty) {
      _filteredUsers = allUsers;
    }

    return Scaffold(
      // ✅ TAMBAHKAN key untuk ScaffoldMessenger
      key: _scaffoldMessengerKey,
      appBar: AppBar(
        title: const Text('Admin - Table Absensi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // ✅ FITUR BARU: Export Button
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => _showExportDialog(context, attendanceProvider, userProvider),
            tooltip: 'Export PDF',
          ),
        ],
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
                  calendarFormat: CalendarFormat.week,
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
                  headerVisible: false,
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

          // User Filter - DIUBAH MENJADI SEARCH BAR
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    labelText: 'Cari User (Username/Email)',
                    hintText: 'Ketik untuk mencari user...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _selectedUserId != null || _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSelection,
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                  ),
                  onTap: () {
                    if (_searchController.text.isEmpty) {
                      setState(() {
                        _showSearchResults = true;
                      });
                    }
                  },
                ),
                const SizedBox(height: 8),
                // Display selected user info
                if (_selectedUserId != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Filter: ${_searchController.text}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: _clearSelection,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Search Results
          if (_showSearchResults && _filteredUsers.isNotEmpty)
            Expanded(
              flex: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                constraints: const BoxConstraints(
                  maxHeight: 200, // Batas maksimal tinggi untuk scroll
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Hasil Pencarian (${_filteredUsers.length})',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () {
                              setState(() {
                                _showSearchResults = false;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const ClampingScrollPhysics(),
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          return ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(user.username),
                            subtitle: Text(user.email),
                            trailing: _selectedUserId == user.id
                                ? const Icon(Icons.check, color: Colors.green)
                                : null,
                            onTap: () => _selectUser(user),
                            dense: true,
                            visualDensity: VisualDensity.compact,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Attendance Table
          Expanded(
            child: _buildAdminAttendanceTable(
              attendanceProvider,
              userProvider,
              allAttendances,
              allUsers,
            ),
          ),
        ],
      ),
    );
  }

  // ... (sisanya tetap sama, method _buildAdminAttendanceTable dan helper methods)
  Widget _buildAdminAttendanceTable(
    AttendanceProvider attendanceProvider,
    UserManagementState userProvider,
    List<Attendance> allAttendances,
    List<User> allUsers,
  ) {
    final selectedDate = _selectedDay ?? DateTime.now();

    // Filter attendances based on selected date and user
    final filteredAttendances =
        allAttendances.where((attendance) {
          final isSameDate =
              _getDateKey(attendance.date) == _getDateKey(selectedDate);
          final isSelectedUser =
              _selectedUserId == null || attendance.userId == _selectedUserId;
          return isSameDate && isSelectedUser;
        }).toList();

    if (filteredAttendances.isEmpty) {
      return const Center(
        child: Text('Tidak ada data absensi untuk tanggal ini'),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Absensi - ${DateFormat('dd MMM yyyy').format(selectedDate)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Total: ${filteredAttendances.length} data',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: filteredAttendances.length,
                itemBuilder: (context, index) {
                  final attendance = filteredAttendances[index];
                  final user = userProvider.getUserById(attendance.userId);
                  return _buildAdminAttendanceRow(
                    attendance,
                    user,
                    attendanceProvider,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminAttendanceRow(
    Attendance attendance,
    User? user,
    AttendanceProvider attendanceProvider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
                    user?.username ?? 'Unknown User',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'No email',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getPresentText(attendance),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getPresentTextColor(attendance),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (attendance.isManualCheckout) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Manual oleh ${attendance.manualCheckoutBy}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.orange,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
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
                  if (attendance.checkIn != null) ...[
                    Text(
                      'Masuk: ${attendance.checkIn!}',
                      style: TextStyle(
                        fontSize: 10,
                        color: _getPresentTextColor(attendance),
                      ),
                    ),
                  ],
                  if (attendance.checkOut != null) ...[
                    Text(
                      'Keluar: ${attendance.displayCheckOut}',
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

          // ✅ FITUR BARU: Action Column (Manual Checkout)
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(8),
              child:
                  attendance.needsCheckout
                      ? ElevatedButton(
                        onPressed:
                            () => _showManualCheckoutDialog(
                              context,
                              attendanceProvider,
                              attendance.userId,
                              attendance.date,
                              user?.username ?? 'User',
                            ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                        ),
                        child: const Text(
                          'End',
                          style: TextStyle(fontSize: 10),
                        ),
                      )
                      : const Text(
                        'Selesai',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for styling
  Color _getPresentColor(Attendance attendance) {
    if (attendance.isPresent) return Colors.green.shade100;
    return Colors.grey.shade100;
  }

  Color _getAbsentColor(Attendance attendance) {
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

  String _getPresentText(Attendance attendance) {
    if (attendance.isPresent) {
      return attendance.checkOut != null ? 'Hadir' : 'Belum Selesai';
    }
    return '-';
  }

  String _getAbsentText(Attendance attendance) {
    if (attendance.isAbsent) return attendance.statusText;
    return '-';
  }

  Color _getPresentTextColor(Attendance attendance) {
    if (attendance.isPresent) {
      return attendance.checkOut != null
          ? Colors.green.shade800
          : Colors.orange.shade800;
    }
    return Colors.grey;
  }

  Color _getAbsentTextColor(Attendance attendance) {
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

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }
}