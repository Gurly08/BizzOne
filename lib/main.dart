import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/dashboardscreen.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pages/admin_attendance.dart';
import 'pages/attendances/attendance.dart';
import 'pages/auth/login.dart';
import 'pages/cashierscreen.dart';
import 'pages/categoryscreen.dart';
import 'pages/logsellingscreen.dart';
import 'pages/profilscreen.dart';
import 'pages/auth/signup.dart';
import 'pages/attendances/usermanagement.dart';
import 'pages/warehousescreen.dart';
import 'routes/attendance_provider.dart';
import 'routes/auth_provider.dart';
import 'routes/cashier_provider.dart';
import 'routes/category_provider.dart';
import 'routes/dasboardreport_provider.dart';
import 'routes/logselling_provider.dart';
import 'routes/targetselling_provider.dart';
import 'routes/user_provider.dart';
import 'test/temporary_admin_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await AuthState.initHive();
  await AttendanceProvider.initHive();
  await DashboardReportProvider.initHive();
  await initializeDateFormatting('id_ID', null);
  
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
        ChangeNotifierProvider(create: (_) => KasirProvider()),
        ChangeNotifierProvider(create: (_) => LogTransaksiProvider()),
        ChangeNotifierProvider(create: (_) => TargetProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => DashboardReportProvider()),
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
          '/kasir': (_) => const KasirScreen(),
          '/log': (_) => const LogSellingScreen(),
          '/gudang': (_) => const GudangScreen(),
          '/category': (_) => const CategoryScreen(),
          '/dashboard': (_) => const Dashboardscreen(),
        },
      ),
    );
  }
}