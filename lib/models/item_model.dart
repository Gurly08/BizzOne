import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../routes/category_provider.dart';
import '../utils/formatter.dart';
import 'category_model.dart';

class Item {
  String nama;
  String kategori;
  String? addedBy;    
  String? restockedBy;
  int harga;
  int qty;
  int stokAvailable;
  int stokTerjual;

  Item({
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.qty,
    required this.stokAvailable,
    required this.stokTerjual,
    this.addedBy,
    this.restockedBy,
  });

  int get subtotal => harga * qty;

  set setQty(int val) => qty = val;
  set setHarga(int val) => harga = val;

  static List<Map<String, dynamic>> _defaultCategories = [
    {'label': 'Makanan', 'value': 'makanan', 'icon': '🍱', 'color': 0xFFE57373},
    {'label': 'Minuman', 'value': 'minuman', 'icon': '🥤', 'color': 0xFF64B5F6},
    {'label': 'Sayuran', 'value': 'sayuran', 'icon': '🥦', 'color': 0xFF81C784},
    {'label': 'Buah', 'value': 'buah', 'icon': '🍎', 'color': 0xFFFFB74D},
  ];
  Map<String, dynamic> getKategoriInfo([BuildContext? context, String? kategoriParam]) {
    final target = kategoriParam ?? kategori;

    if (context != null) {
      try {
        final provider = Provider.of<CategoryProvider>(context, listen: false);
        final cat = provider.categories.firstWhere(
          (c) => c.value == target,
          orElse: () => Category(label: '-', value: '', icon: '', color: 0xFF9E9E9E),
        );
        return cat.toMap();
      } catch (e) {
        // kalau provider error / tidak tersedia, lanjut fallback ke default
      }
    }

    // fallback ke default list (safe untuk properti tanpa context)
    return _defaultCategories.firstWhere(
      (c) => c['value'] == target,
      orElse: () => {'label': '-', 'value': '', 'icon': '', 'color': 0xFF9E9E9E},
    );
  }

    static List<Map<String, dynamic>> getCategories(BuildContext context) {
    try {
      final provider = Provider.of<CategoryProvider>(context, listen: false);
      return provider.categories.map((cat) => cat.toMap()).toList();
    } catch (e) {
      // fallback kalau CategoryProvider tidak tersedia
      return _defaultCategories;
    }
  }


  // --- Property-compatible getter (menggunakan default lookup bila tidak ada context) ---
  Map<String, dynamic> get kategoriInfo => getKategoriInfo();

  String get kategoriLabel => kategoriInfo['label'] ?? '-';
  String get kategoriIcon => kategoriInfo['icon'] ?? '';
  Color get kategoriColor => Color(kategoriInfo['color'] ?? 0xFF9E9E9E);

  // 🔸 Formatter Output
  String get hargaFormat => formatter.format(harga);
  String get subtotalFormat => formatter.format(subtotal);
}
