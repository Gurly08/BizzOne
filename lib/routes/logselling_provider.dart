import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/monthlydata_model.dart';
import '../models/salesdata_model.dart';
import '../models/transaksilog_model.dart';
import '../models/yeardata_model.dart';
import 'targetselling_provider.dart';

class LogTransaksiProvider with ChangeNotifier {
  List<TransaksiLog> _logList = [];
  List<TransaksiLog> get logs => _logList;

  bool _isLoading = false;
  bool get isLoading => _isLoading; 

  //fetchlog untuk mengatur tampilan dashboard jika belum ada data logselling 
  Future<void> fetchLogs() async {
    _isLoading = true;
    notifyListeners(); 

    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners(); 
  }

  void tambahLog(TransaksiLog log) {
    _logList.insert(0, log);
    _clearCache();
    notifyListeners();
  }

  // ===Method untuk Line Chart (Harian per Jam)===
  List<SalesData> getDailySales(DateTime selectedDate) {
    // Filter log berdasarkan hari yang dipilih
    final dailyLogs =
        _logList
            .where(
              (log) =>
                  log.tanggal.year == selectedDate.year &&
                  log.tanggal.month == selectedDate.month &&
                  log.tanggal.day == selectedDate.day,
            )
            .toList();

    // Konversi ke SalesData per transaksi (bukan per jam)
    final salesByMinute =
        dailyLogs.map((log) {
          return SalesData(
            date: log.tanggal,
            totalSales: log.total.toDouble(),
            itemsSold: log.items.fold(0, (sum, item) => sum + item.qty),
          );
        }).toList();

    // 🔥 Sorting berdasarkan waktu (terlama -> terbaru)
    salesByMinute.sort((a, b) => a.date.compareTo(b.date));

    return salesByMinute;
  }

  // Untuk navigasi hari
  List<SalesData> getPreviousDaySales(DateTime currentDate) {
    final previousDate = currentDate.subtract(const Duration(days: 1));
    return getDailySales(previousDate);
  }
  // ===Method untuk Line Chart (Harian per Jam)===

  // ===penambahan untuk monthly bar chart===
  final Map<String, List<MonthlySalesData>> _monthlyCache = {};
  // === Monthly Chart Methods ===
  List<MonthlySalesData> getMonthlySales(int year, int month) {
    final cacheKey = '$year-$month';
    
    // Return cached data if available
    if (_monthlyCache.containsKey(cacheKey)) {
      if (kDebugMode) print('Using cached data for $cacheKey');
      return _monthlyCache[cacheKey]!;
    }

    // Calculate fresh data
    final monthlyLogs = _logList.where((log) => 
      log.tanggal.year == year && 
      log.tanggal.month == month
    ).toList();

    final categorySales = <String, double>{};
    double total = 0;

    for (final log in monthlyLogs) {
      total += log.total;
      for (final item in log.items) {
        categorySales.update(
          item.kategori,
          (value) => value + item.subtotal,
          ifAbsent: () => item.subtotal.toDouble(),
        );
      }
    }

    // Cache the result
    final result = [
      MonthlySalesData(
        year: year,
        month: month,
        totalSales: total,
        categorySales: categorySales,
      )
    ];
    
    _monthlyCache[cacheKey] = result;
    if (kDebugMode) print('New data cached for $cacheKey');
    return result;
  }
  // ===penambahan untuk monthly bar chart===

  //===penambahan untuk yearly pie chart===
  final Map<int, YearlyProgressData> _yearlyProgressCache = {};
  // Metode baru untuk menghapus cache tahunan
  void clearYearlyProgressCache(int year) {
    _yearlyProgressCache.remove(year);
    if (kDebugMode) {
      print('Cache tahunan untuk $year dibersihkan.');
    }
    notifyListeners(); // Penting: ini akan memicu rebuild di UI
  }

  YearlyProgressData getYearlyProgress(int year, {TargetProvider? targetProvider}){
    // Return cached data if available
    if (_yearlyProgressCache.containsKey(year) && targetProvider == null) {
      return _yearlyProgressCache[year]!;
    }

    // Calculate fresh data
    final monthlyProgress = <int, double>{};
    final monthlyTargets = <int,double>{};
    
    // Inisialisasi semua bulan dengan 0
    for (var month = 1; month <= 12; month++) {
      monthlyProgress[month] = 0.0;
      monthlyTargets[month] = targetProvider?.getMonthlyTarget(year, month) ?? 150000000;
    }

    // Hitung progress untuk bulan yang ada data
    final monthsWithData = _logList.map((log) => log.tanggal.month).toSet();
    
    for (final month in monthsWithData) {
      final monthlyLogs = _logList.where((log) => 
        log.tanggal.year == year && 
        log.tanggal.month == month
      ).toList();
      
      final totalSales = monthlyLogs.fold(0.0, (sum, log) => sum + log.total);
      final target = monthlyTargets[month]!;
      final progress = (totalSales / target) * 100;
      monthlyProgress[month] = progress.clamp(0.0, 100.0); // Batasi antara 0-100%
    }

    // Cache the result
    final result = YearlyProgressData(
      year: year,
      monthlyProgress: monthlyProgress,
      monthlyTargets: monthlyTargets,
    );
    
    _yearlyProgressCache[year] = result;
    return result;
  }
  //===penambahan untuk yearly pie chart===

  // === Cache Management ===
  void _clearCache() {
    _monthlyCache.clear();
    _yearlyProgressCache.clear();
    if (kDebugMode) {
      print('Cache cleared');
    }
  }

  

  // Contoh data dummy (hapus setelah testing)
  // void initDummyData() {
  //   _logList.addAll([
  //     TransaksiLog(
  //       tanggal: DateTime.now().copyWith(hour: 10, minute: 30),
  //       items: [],
  //       total: 2500000,
  //       uangPembeli: 3000000,
  //       kembalian: 500000,
  //     ),
  //     TransaksiLog(
  //       tanggal: DateTime.now().copyWith(hour: 15, minute: 45),
  //       items: [],
  //       total: 1500000,
  //       uangPembeli: 2000000,
  //       kembalian: 500000,
  //     ),
  //   ]);
  //   notifyListeners();
  // }
}
