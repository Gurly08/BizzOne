import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import '../../utils/formatter.dart';
// ignore: unused_import
import '../routes/auth_provider.dart';
import '../routes/dasboardreport_provider.dart';
import '../routes/logselling_provider.dart';
import '../routes/targetselling_provider.dart';
import '../widgets/bar_chart_monthly.dart';
import '../widgets/input_target.dart';
import '../widgets/line_chart_daily.dart';
import '../widgets/pie_chart_yearly.dart';

class Dashboardscreen extends StatefulWidget {
  const Dashboardscreen({super.key});

  @override
  State<Dashboardscreen> createState() => _DashboardscreenState();
}

class _DashboardscreenState extends State<Dashboardscreen> {
  DateTime _selectedDate = DateTime.now();
  int _currentYear = DateTime.now().year;

  // Add GlobalKey for export PDF
  final GlobalKey _lineChartKey = GlobalKey();
  final GlobalKey _barChartKey = GlobalKey();
  final GlobalKey _pieChartKey = GlobalKey();

  void _goToPreviousDay() {
    setState(
      () => _selectedDate = _selectedDate.subtract(const Duration(days: 1)),
    );
  }

  void _goToNextDay() {
    if (_selectedDate.isBefore(DateTime.now())) {
      setState(
        () => _selectedDate = _selectedDate.add(const Duration(days: 1)),
      );
    }
  }

  void _changeYear(int yearOffset) {
    setState(() => _currentYear += yearOffset); // Fungsi navigasi tahun
  }

  void _changeMonth(DateTime newMonth) {
    setState(() => _selectedDate = newMonth);
  }

  //method export pdf
  Future<void> _exportToPdf() async {
    final reportProvider = Provider.of<DashboardReportProvider>(
      context, 
      listen: false
    );
    
    await reportProvider.exportDashboardToPdf(
      context: context,
      lineChartKey: _lineChartKey,
      barChartKey: _barChartKey,
      pieChartKey: _pieChartKey,
      selectedDate: _selectedDate,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LogTransaksiProvider>(context, listen: false).fetchLogs();
    });
    // Untuk testing (hapus setelah data real tersedia)
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Provider.of<LogTransaksiProvider>(context, listen: false).initDummyData();
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true, 
        title: const Text('Dashboard Selling'),
        actions: [
          // Tambahkan tombol export di AppBar
          Consumer<DashboardReportProvider>(
            builder: (context, reportProvider, _) {
              return IconButton(
                icon: reportProvider.isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Icon(Icons.picture_as_pdf),
                onPressed: reportProvider.isLoading ? null : _exportToPdf,
                tooltip: 'Export to PDF',
              );
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Consumer<LogTransaksiProvider>(
          builder: (context, logProvider, _) {
            if (logProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.blue,
                  strokeWidth: 3,
                ),
              );
            }

            if (logProvider.logs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text(
                      'Tidak ada transaksi sama sekali.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Tambahkan transaksi untuk melihat laporan.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: 4, // 1. Line Chart, 2. Other charts (to be added)
              itemBuilder: (context, index) {
                switch (index) {
                  case 0:
                    return _buildLineChartSection(context);
                  case 1:
                    return _buildMonthlyChartSection(context);
                  case 2:
                    return _buildYearlyProgressSection(context);
                  default:
                    return _buildExportHistorySection(context);
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildLineChartSection(BuildContext context) {
    final logProvider = Provider.of<LogTransaksiProvider>(
      context,
      listen: true,
    );
    final salesData = logProvider.getDailySales(_selectedDate);
    final isDataAvailable = logProvider.logs.any(
      (log) =>
          log.tanggal.year == _selectedDate.year &&
          log.tanggal.month == _selectedDate.month &&
          log.tanggal.day == _selectedDate.day,
    );

    final isDailyLoading = salesData.isEmpty && isDataAvailable;
    final totalSales = salesData.fold(
      0.0,
      (sum, data) => sum + data.totalSales,
    );

    return Card(
      color: const Color.fromARGB(136, 27, 195, 233),
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Date Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _goToPreviousDay,
                ),
                Text(
                  dateFormatter.format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed:
                      _selectedDate.isBefore(DateTime.now())
                          ? _goToNextDay
                          : null,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Loading Indicator or Content
            if (isDailyLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: FutureBuilder(
                    future: Future.delayed(const Duration(milliseconds: 300)),
                    builder:
                        (_, snapshot) =>
                            snapshot.connectionState == ConnectionState.done
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                )
                                : const SizedBox(),
                  ),
                ),
              )
            else ...[
              // Daily Sales Summary
              Center(
                child: Text(
                  'Daily Selling Report: ${formatter.format(totalSales)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Line Chart with fixed height
              RepaintBoundary(
                key: _lineChartKey,
                child: SizedBox(
                  height: 300,
                  child:
                      salesData.isEmpty
                          ? const Center(
                            child: Text(
                              'Tidak ada transaksi hari ini',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                          : ChartLineDaily(salesData: salesData),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  //monthlychartbar
  Widget _buildMonthlyChartSection(BuildContext context) {
    final logProvider = Provider.of<LogTransaksiProvider>(
      context,
      listen: true,
    );
    final now = _selectedDate;
    final monthlyData = logProvider.getMonthlySales(now.year, now.month);

    return Card(
      color: const Color.fromARGB(136, 97, 205, 187),
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed:
                      () => _changeMonth(DateTime(now.year, now.month - 1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Center(
                  child: Text(
                    'Monthly: ${monthlyData.first.monthLabel}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed:
                      now.month < DateTime.now().month
                          ? () =>
                              _changeMonth(DateTime(now.year, now.month + 1))
                          : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),

            const SizedBox(height: 15),
            RepaintBoundary(
              key: _barChartKey,
              child: SizedBox(
                height: 300,
                child:
                    monthlyData.first.categorySales.isEmpty
                        ? const Center(child: Text('No data available'))
                        : BarChartMonthly(monthlyData: monthlyData),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dashboardscreen.dart
  Widget _buildYearlyProgressSection(BuildContext context) {
    final logProvider = Provider.of<LogTransaksiProvider>(
      context,
      listen: true,
    );
    final targetProvider = Provider.of<TargetProvider>(context, listen: true);

    // Gunakan data dummy jika tahun 2024 dipilih
    final yearlyData =
        _currentYear == 2024
            ? PieChartYearly.dummyData2024
            : logProvider.getYearlyProgress(
              _currentYear,
              targetProvider: targetProvider,
            );

    final bool hasData = yearlyData.monthlyProgress.values.any(
      (value) => value > 0);

    void _showTargetInputDialog(int month) async {
      if (_currentYear == 2024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data 2024 adalah contoh dan tidak bisa diubah'),
          ),
        );
        return;
      }

      final currentTarget = yearlyData.monthlyTargets[month] ?? 50000000;
      final newTarget = await showDialog<double>(
        context: context,
        builder:
            (context) => TargetInput(
              year: _currentYear,
              month: month,
              initialValue: currentTarget,
            ),
      );

      if (newTarget != null && newTarget != currentTarget) {
        // 1. Perbarui TargetProvider
        targetProvider.setMonthlyTarget(_currentYear, month, newTarget);

        // 2. 💡 Panggil metode baru untuk membersihkan cache LogTransaksiProvider
        Provider.of<LogTransaksiProvider>(
          context,
          listen: false,
        ).clearYearlyProgressCache(_currentYear);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Target ${month} / ${_currentYear} diperbarui'),
          ),
        );
      }
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _changeYear(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  'Progress Tahunan: $_currentYear',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed:
                      _currentYear < DateTime.now().year
                          ? () => _changeYear(1)
                          : null,
                  icon: const Icon(Icons.chevron_right),
                ),
                if (_currentYear == 2024)
                  const Tooltip(
                    message: 'Data contoh tahun 2024',
                    child: Icon(Icons.info_outline, color: Colors.blue),
                  ),
              ],
            ),
            const Divider(),
            RepaintBoundary(
              key: _pieChartKey,
              child: hasData
                  ? PieChartYearly(
                    yearlyData: yearlyData,
                    onMonthTap:
                        _currentYear == 2024
                            ? (month) {}
                            : _showTargetInputDialog,
                  )
                  : const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'Belum ada data di tahun ini.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportHistorySection(BuildContext context) {
  return Consumer<DashboardReportProvider>(
    builder: (context, reportProvider, _) {
      return FutureBuilder<List<Map<String, dynamic>>>(
        future: reportProvider.getExportHistory(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const SizedBox(); // Sembunyikan jika tidak ada history
          }

          final history = snapshot.data!;
          
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Export PDF',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => reportProvider.clearExportHistory(),
                        tooltip: 'Hapus Riwayat',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...history.reversed.take(5).map((record) => ListTile(
                    leading: const Icon(Icons.picture_as_pdf),
                    title: Text(
                      'Laporan ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(record['export_date']))}',
                    ),
                    subtitle: Text(
                      '${(record['file_size'] / 1024).toStringAsFixed(1)} KB',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () => OpenFilex.open(record['file_path']),
                    ),
                  )).toList(),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  // ignore: unused_element
  Widget _buildPlaceholderForOtherCharts() {
    return const SizedBox();
  }
}