import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pages/admin_attendance.dart';
import 'pages/attendances/attendance.dart';
import 'pages/auth/login.dart';
import 'pages/profilscreen.dart';
import 'pages/auth/signup.dart';
import 'pages/attendances/usermanagement.dart';
import 'routes/attendance_provider.dart';
import 'routes/auth_provider.dart';
import 'routes/user_provider.dart';
import 'test/temporary_admin_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await AuthState.initHive();
  await AttendanceProvider.initHive();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()..checkLoginStatus()),
        ChangeNotifierProvider(create: (_) => UserManagementState()),
        ChangeNotifierProxyProvider<AuthState, AttendanceProvider>(
          create: (context) => AttendanceProvider(AuthState()),
          update: (context, authState, attendanceProvider) => 
              AttendanceProvider(authState),
        ),
      ],
      child: MaterialApp(
        title: 'Employee Attendance App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) {
            final authState = Provider.of<AuthState>(context);
            if (authState.isLoggedIn) {
              return const ProfileScreen();
            } else {
              return const LoginPage();
            }
          },
          '/login': (context) => const LoginPage(),
          '/signup': (context) => const SignupPage(),
          '/user-management': (context) => const UserManagementPage(),
          '/attendance': (context) => const AttendanceScreen(),
          '/admin-attendance': (context) => const AdminAttendanceScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/set-admin': (context) => const SetAdminPage(),
        },
      ),
    );
  }
}