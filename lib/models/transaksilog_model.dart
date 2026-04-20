import 'item_model.dart';

class TransaksiLog {
  final DateTime tanggal;
  final List<Item> items;
  final int total;
  final int uangPembeli;
  final int kembalian;
  final String? staffName;

  TransaksiLog({
    required this.tanggal,
    required this.items,
    required this.total,
    required this.uangPembeli,
    required this.kembalian,
    required this.staffName,
  });
}
