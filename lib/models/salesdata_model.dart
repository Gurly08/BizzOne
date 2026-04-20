class SalesData {
  final DateTime date;
  final double totalSales;
  final int itemsSold;

  SalesData({
    required this.date,
    required this.totalSales,
    required this.itemsSold,
  });

  // Format jam (contoh: "14:00")
  String get hourLabel => 
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}