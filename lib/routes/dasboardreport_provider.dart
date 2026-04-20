import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
// ignore: unused_import
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import '../models/salesdata_model.dart';
import '../models/monthlydata_model.dart';
import '../models/yeardata_model.dart';
import '../routes/logselling_provider.dart';
import '../routes/targetselling_provider.dart';

class DashboardReportProvider with ChangeNotifier {
  late Box _dashboardBox;
  final DateFormat _dateFormat = DateFormat('dd MMMM yyyy HH:mm');
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool _isLoading = false;
  String? _error;

  DashboardReportProvider() {
    _initBox();
  }

  // Inisialisasi Hive box
  static Future<void> initHive() async {
    await Hive.openBox('dashboard_reports');
  }

  Future<void> _initBox() async {
    _dashboardBox = Hive.box('dashboard_reports');
  }

  // Getter untuk state
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Export to PDF - metode utama yang disederhanakan
  Future<void> exportDashboardToPdf({
    required BuildContext context,
    GlobalKey? lineChartKey,
    GlobalKey? barChartKey,
    GlobalKey? pieChartKey,
    DateTime? selectedDate,
  }) async {
    try {
      _setLoading(true);

      // Ambil data langsung dari provider yang ada di dashboard
      final logProvider = Provider.of<LogTransaksiProvider>(
        context,
        listen: false,
      );
      final targetProvider = Provider.of<TargetProvider>(
        context,
        listen: false,
      );

      final now = selectedDate ?? DateTime.now();

      // Dapatkan data langsung dari provider dashboard
      final dailyData = logProvider.getDailySales(now);
      final monthlyData = logProvider.getMonthlySales(now.year, now.month);
      final yearlyData = logProvider.getYearlyProgress(
        now.year,
        targetProvider: targetProvider,
      );

      // Render charts to images
      final lineChartImage = await _captureChart(lineChartKey);
      final barChartImage = await _captureChart(barChartKey);
      final pieChartImage = await _captureChart(pieChartKey);

      // Create PDF
      final pdf = pw.Document();

      // Page 1: Header & Summary
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return _buildSummaryPage(
              dailyData: dailyData,
              monthlyData: monthlyData,
              yearlyData: yearlyData,
              selectedDate: now,
            );
          },
        ),
      );

      // Page 2: Line Chart
      if (lineChartImage != null) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return _buildChartPage(
                title: 'Penjualan Harian',
                image: lineChartImage,
                description:
                    'Grafik perkembangan penjualan harian - ${DateFormat('dd MMM yyyy').format(now)}',
              );
            },
          ),
        );
      }

      // Page 3: Bar Chart
      if (barChartImage != null) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return _buildChartPage(
                title: 'Penjualan per Kategori',
                image: barChartImage,
                description:
                    'Distribusi penjualan berdasarkan kategori barang - ${DateFormat('MMM yyyy').format(now)}',
              );
            },
          ),
        );
      }

      // Page 4: Pie Chart
      if (pieChartImage != null) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return _buildChartPage(
                title: 'Progress Target Tahunan',
                image: pieChartImage,
                description:
                    'Progress pencapaian target penjualan tahunan - ${now.year}',
              );
            },
          ),
        );
      }

      // Save and open file
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final downloadsPath = r'C:\Users\bagas\Downloads';
      final fileName = 'dashboard_report_$timestamp.pdf';
      final filePath = path.join(downloadsPath, fileName);
      final file = File(filePath);

      await file.writeAsBytes(await pdf.save());
      await OpenFilex.open(file.path);

      // Save export history
      await _saveExportHistory(
        file.path,
        timestamp,
        dailyData.length,
        monthlyData.length,
      );

      _setLoading(false);
      notifyListeners();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF berhasil diexport: ${file.path}'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _setLoading(false);
      _setError('Error exporting PDF: $e');
      notifyListeners();

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal export PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
      rethrow;
    }
  }

  // Simpan history export
  Future<void> _saveExportHistory(
    String filePath,
    int timestamp,
    int dailyCount,
    int monthlyCount,
  ) async {
    try {
      final history = _dashboardBox.get(
        'export_history',
        defaultValue: <Map>[],
      );

      final newRecord = {
        'file_path': filePath,
        'exported_at': timestamp,
        'file_size': await File(filePath).length(),
        'data_count': {'daily': dailyCount, 'monthly': monthlyCount},
        'export_date': DateTime.now().toIso8601String(),
      };

      history.add(newRecord);
      await _dashboardBox.put('export_history', history);
    } catch (e) {
      print('Error saving export history: $e');
    }
  }

  // Capture chart sebagai image
  Future<Uint8List?> _captureChart(GlobalKey? chartKey) async {
    try {
      if (chartKey == null || chartKey.currentContext == null) return null;

      final repaintBoundary =
          chartKey.currentContext!.findRenderObject() as RenderRepaintBoundary?;
      if (repaintBoundary == null) return null;

      final image = await repaintBoundary.toImage();
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      print('Error capturing chart: $e');
      return null;
    }
  }

  // PDF Building Methods
  pw.Widget _buildSummaryPage({
    required List<SalesData> dailyData,
    required List<MonthlySalesData> monthlyData,
    required YearlyProgressData yearlyData,
    required DateTime selectedDate,
  }) {
    final totalSales = dailyData.fold(
      0.0,
      (sum, data) => sum + data.totalSales,
    );
    final bestCategory = _findBestCategory(monthlyData);
    final yearlyProgress = yearlyData.yearlyProgress;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildHeader(selectedDate),
        pw.SizedBox(height: 20),
        pw.Text(
          'Ringkasan Dashboard Penjualan',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 15),
        _buildSummaryCard(
          'Total Penjualan Hari Ini',
          _currencyFormat.format(totalSales),
        ),
        pw.SizedBox(height: 10),
        _buildSummaryCard('Kategori Terlaris', bestCategory),
        pw.SizedBox(height: 10),
        _buildSummaryCard(
          'Progress Target Tahunan',
          '${yearlyProgress.toStringAsFixed(1)}%',
        ),
        pw.SizedBox(height: 20),
        _buildMonthlyProgress(yearlyData),
        pw.SizedBox(height: 20),
        _buildDataSummary(dailyData.length, monthlyData.length, yearlyData),
        pw.Spacer(),
        _buildFooter(),
      ],
    );
  }

  pw.Widget _buildHeader(DateTime selectedDate) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'LAPORAN DASHBOARD PENJUALAN',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Periode: ${DateFormat('dd MMM yyyy').format(selectedDate)}',
              style: pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'Dibuat: ${_dateFormat.format(DateTime.now())}',
              style: pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.blue, width: 1),
          ),
          child: pw.Text(
            'BizzOne',
            style: pw.TextStyle(
              fontSize: 12,
              color: PdfColors.blue,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryCard(String title, String value) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 12)),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildMonthlyProgress(YearlyProgressData yearlyData) {
    final completedMonths =
        yearlyData.monthlyProgress.entries.where((e) => e.value > 0).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Progress Bulanan:',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        completedMonths.isEmpty
            ? pw.Text(
              'Belum ada data progress bulanan',
              style: const pw.TextStyle(fontSize: 10),
            )
            : pw.Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  completedMonths.map((entry) {
                    final month = entry.key;
                    final progress = entry.value;
                    final monthName = DateFormat(
                      'MMM',
                    ).format(DateTime(0, month));

                    return pw.Container(
                      width: 60,
                      padding: const pw.EdgeInsets.all(8),
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey300),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Column(
                        children: [
                          pw.Text(
                            monthName,
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                          pw.Text(
                            '${progress.toStringAsFixed(0)}%',
                            style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold,
                              color:
                                  progress >= 100
                                      ? PdfColors.green
                                      : PdfColors.orange,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
      ],
    );
  }

  pw.Widget _buildDataSummary(
    int dailyCount,
    int monthlyCount,
    YearlyProgressData yearlyData,
  ) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Ringkasan Data:',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Data Harian: $dailyCount records',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Data Bulanan: $monthlyCount records',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Target Tahunan: ${_currencyFormat.format(yearlyData.targetAmountForPdf)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Text(
            'Pencapaian Saat Ini: ${_currencyFormat.format(yearlyData.currentAmountForPdf)}',
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildChartPage({
    required String title,
    required Uint8List image,
    required String description,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildHeader(DateTime.now()),
        pw.SizedBox(height: 20),
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 5),
        pw.Text(description, style: const pw.TextStyle(fontSize: 12)),
        pw.SizedBox(height: 20),
        pw.Center(
          child: pw.Image(pw.MemoryImage(image), width: 400, height: 300),
        ),
        pw.Spacer(),
        _buildFooter(),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '© ${DateTime.now().year} Company Name - Confidential',
            style: const pw.TextStyle(fontSize: 8),
          ),
          pw.Text('Halaman ', style: const pw.TextStyle(fontSize: 8)),
        ],
      ),
    );
  }

  String _findBestCategory(List<MonthlySalesData> monthlyData) {
    if (monthlyData.isEmpty || monthlyData.first.categorySales.isEmpty)
      return '-';

    final bestEntry = monthlyData.first.categorySales.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );

    return '${bestEntry.key} (${_currencyFormat.format(bestEntry.value)})';
  }

  // Get export history
  Future<List<Map<String, dynamic>>> getExportHistory() async {
    try {
      final history = _dashboardBox.get(
        'export_history',
        defaultValue: <Map>[],
      );
      return history
          .map<Map<String, dynamic>>((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (e) {
      print('Error getting export history: $e');
      return [];
    }
  }

  // Clear export history
  Future<void> clearExportHistory() async {
    try {
      await _dashboardBox.put('export_history', []);
      notifyListeners();
    } catch (e) {
      print('Error clearing export history: $e');
    }
  }

  // Helper methods untuk set state
  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }
}
