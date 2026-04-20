import '../../utils/formatter.dart';

class MonthlySalesData {
  final int year;
  final int month;
  final double totalSales;
  final Map<String, double> categorySales; // Breakdown per kategori

  MonthlySalesData({
    required this.year,
    required this.month,
    required this.totalSales,
    required this.categorySales,
  });

  // Helper untuk format bulan (contoh: "Jul 2023")
  String get monthLabel {
    final date = DateTime(year, month);
    return '${dateFormatter.format(date).split(' ')[1]} $year';
  }
}