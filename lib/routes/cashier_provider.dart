import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import 'category_provider.dart';

class KasirProvider with ChangeNotifier {
  final List<Item> _items = [];
  final List<Item> _daftarBarang = []; // ✅ Barang dari gudang

  int _uangPembeli = 0;

  // ======= GETTER =======
  List<Item> get items => _items;
  List<Item> get daftarBarang => _daftarBarang;

  int get uangPembeli => _uangPembeli;
  int get total => _items.fold(0, (sum, item) => sum + item.subtotal);
  int get kembalian => _uangPembeli - total;

  // ======= ITEM OPERATIONS =======
  void tambahItem(Item item) {
    _items.add(item);
    notifyListeners();
  }

  void inputUang(int jumlah) {
    _uangPembeli = jumlah;
    notifyListeners();
  }

  void reset() {
    _items.clear();
    _uangPembeli = 0;
    notifyListeners();
  }

  // 🔴 Hapus satu item dari list transaksi
  void hapusItem(Item item) {
    _items.remove(item);
    notifyListeners();
  }

  // ======= GUDANG / INVENTORY =======

  /// ✅ Tambah barang awal (untuk dummy data atau CRUD)
  void tambahBarangGudang(Item item) {
    _daftarBarang.add(item);
    notifyListeners();
  }

  /// ✅ Update stok & terjual setelah pembayaran
  void updateStokSetelahBayar() {
    for (final item in _items) {
      final index = _daftarBarang.indexWhere((e) => e.nama == item.nama);
      if (index != -1) {
        _daftarBarang[index].stokAvailable -= item.qty;
        _daftarBarang[index].stokTerjual += item.qty;
      }
    }
    notifyListeners();
  }

  void tambahStok(String namaItem, int jumlah) {
    final index = _daftarBarang.indexWhere((e) => e.nama == namaItem);
    if (index != -1) {
      _daftarBarang[index].stokAvailable += jumlah;
      notifyListeners();
    }
  }

  void buatBarangBaru({
    required BuildContext context,
    required String nama,
    required String kategori,
    required int harga,
    required int stok,
    required String addedBy,
  }) {
    final categoryProvider = Provider.of<CategoryProvider>(
      context,
      listen: false,
    );
    final validCategories = categoryProvider.categories;

    final isValidKategori = validCategories.any((cat) => cat.value == kategori);

    if (!isValidKategori) {
      throw Exception('Kategori tidak valid');
    }

    final item = Item(
      nama: nama,
      kategori: kategori,
      harga: harga,
      qty: 0,
      stokAvailable: stok,
      stokTerjual: 0,
      addedBy: addedBy,
    );
    tambahBarangGudang(item);
  }

  void restokBarang(String namaItem, int jumlah, String restockedBy) {
    final index = _daftarBarang.indexWhere((e) => e.nama == namaItem);
    if (index != -1) {
      final item = _daftarBarang[index];
      item.stokAvailable += jumlah;
      item.restockedBy = restockedBy;
      notifyListeners();
    }
  }

  /// (Opsional) Reset semua barang di gudang
  void resetGudang() {
    _daftarBarang.clear();
    notifyListeners();
  }
}
