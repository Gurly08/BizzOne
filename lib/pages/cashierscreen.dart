// 🧾 kasir_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:provider/provider.dart';
import '../../utils/formatter.dart';
import '../models/item_model.dart';
import '../models/transaksilog_model.dart';
// ignore: unused_import
import '../routes/auth_provider.dart';
import '../routes/cashier_provider.dart';
import '../routes/logselling_provider.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController uangController = TextEditingController();
  List<Item> filteredItems = [];

  Item? selectedItem;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final kasir = Provider.of<KasirProvider>(context, listen: false);
      if (kasir.daftarBarang.isEmpty) {
        kasir.tambahBarangGudang(
          Item(
            nama: 'Nasi Goreng',
            kategori: 'makanan',
            harga: 15000,
            qty: 0,
            stokAvailable: 100,
            stokTerjual: 0,
          ),
        );
        kasir.tambahBarangGudang(
          Item(
            nama: 'Es Teh Manis',
            kategori: 'minuman',
            harga: 5000,
            qty: 0,
            stokAvailable: 50,
            stokTerjual: 0,
          ),
        );
      }
      // 🔍 setstate untuk fitur search
      setState(() {
        filteredItems = kasir.daftarBarang;
      });

      searchController.addListener(() {
        final query = searchController.text.toLowerCase();
        setState(() {
          filteredItems =
              kasir.daftarBarang
                  .where((item) => item.nama.toLowerCase().contains(query))
                  .toList();
        });
      });
    });
  }

  @override
  void dispose() {
    qtyController.dispose();
    uangController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kasir = Provider.of<KasirProvider>(context);
    final authProvider = Provider.of<AuthState>(context, listen: false);
    final currentUser = authProvider.currentUser;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Kasir App')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // === INPUT PRODUK ===
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  labelText: 'Cari Nama Barang',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 8),

              // List hasil pencarian
              if (searchController.text.isNotEmpty)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.3,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: filteredItems.length,
                    itemBuilder: (_, i) {
                      final item = filteredItems[i];
                      return ListTile(
                        title: Text(item.nama),
                        subtitle: Text(
                          'Stok: ${item.stokAvailable} | ${formatter.format(item.harga)}',
                        ),
                        onTap: () {
                          setState(() {
                            selectedItem = item;
                            searchController.clear(); // Kosongkan setelah pilih
                          });
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 12),

              if (selectedItem != null)
                Wrap(
                  spacing: 8.0, // Jarak antar item (horizontal)
                  runSpacing: 8.0, // Jarak antar baris (vertikal)
                  children: [
                    // KONTENER NAMA PRODUK
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: 150, // Anda bisa sesuaikan lebar minimal
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.purple.shade50,
                        border: Border.all(color: Colors.purple),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nama',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(selectedItem!.nama),
                        ],
                      ),
                    ),

                    // KONTENER HARGA
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: 120, // Anda bisa sesuaikan lebar minimal
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.green.shade50,
                        border: Border.all(color: Colors.green),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Harga',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(formatter.format(selectedItem!.harga)),
                        ],
                      ),
                    ),

                    // KONTENER KATEGORI
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: 120, // Anda bisa sesuaikan lebar minimal
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.orange.shade50,
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kategori',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${selectedItem!.getKategoriInfo(context)['label']} ${selectedItem!.getKategoriInfo(context)['icon']}',
                          ),
                        ],
                      ),
                    ),

                    // KONTENER STOK
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: 120, // Anda bisa sesuaikan lebar minimal
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.blue.shade50,
                        border: Border.all(color: Colors.blue),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stok',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('${selectedItem!.stokAvailable} tersedia'),
                        ],
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 8),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Qty'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (selectedItem == null) return;

                  final qty = int.tryParse(qtyController.text) ?? 0;
                  if (qty <= 0 || qty > selectedItem!.stokAvailable) return;

                  // Buat salinan item untuk transaksi
                  final itemBaru = Item(
                    nama: selectedItem!.nama,
                    kategori: selectedItem!.kategori,
                    harga: selectedItem!.harga,
                    qty: qty,
                    stokAvailable: selectedItem!.stokAvailable,
                    stokTerjual: selectedItem!.stokTerjual,
                  );

                  kasir.tambahItem(itemBaru);
                  qtyController.clear();
                },
                child: const Text('Tambah Produk'),
              ),

              const Divider(),

              // === DAFTAR PRODUK DIBELI ===
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.3,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: kasir.items.length,
                  itemBuilder: (_, i) {
                    final item = kasir.items[i];
                    return ListTile(
                      title: Text('${item.nama} (${item.qty} pcs)'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(formatter.format(item.subtotal)),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              kasir.hapusItem(item);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const Divider(),

              // === PEMBAYARAN ===
              TextField(
                controller: uangController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Uang Pembeli'),
              ),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final uang = int.tryParse(uangController.text) ?? 0;
                        kasir.inputUang(uang);

                        if (uang < kasir.total) return;

                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: const Text('🧾 Struk Kasir'),
                                content: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Nama Staff : ${currentUser?.username ?? 'Unknown User'}'),
                                      Text(
                                        'Tanggal       : ${dateFormatter.format(DateTime.now())}',
                                      ),
                                      Text(
                                        'Waktu         : ${timeFormatter.format(DateTime.now())}',
                                      ),
                                      const Divider(),
                                      ...kasir.items.map(
                                        (item) => Text(
                                          '${item.nama} (${item.qty} pcs): ${formatter.format(item.subtotal)}',
                                        ),
                                      ),
                                      const Divider(),
                                      Text(
                                        'Total        : ${formatter.format(kasir.total)}',
                                      ),
                                      Text(
                                        'Uang         : ${formatter.format(kasir.uangPembeli)}',
                                      ),
                                      Text(
                                        'Kembalian : ${formatter.format(kasir.kembalian)}',
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Provider.of<LogTransaksiProvider>(
                                        context,
                                        listen: false,
                                      ).tambahLog(
                                        TransaksiLog(
                                          tanggal: DateTime.now(),
                                          items: List.from(kasir.items),
                                          total: kasir.total,
                                          uangPembeli: kasir.uangPembeli,
                                          kembalian: kasir.kembalian,
                                          staffName: currentUser?.username ?? 'Unknown User',
                                        ),
                                      );

                                      kasir.updateStokSetelahBayar();
                                      kasir.reset();
                                      uangController.clear();

                                      Navigator.pop(context);
                                    },
                                    child: const Text('Selesai Pembayaran'),
                                  ),
                                ],
                              ),
                        );
                      },
                      child: const Text('Bayar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        kasir.reset();
                        qtyController.clear();
                        uangController.clear();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaksi dibatalkan')),
                        );
                      },
                      icon: const Icon(Icons.cancel),
                      label: const Text('Batalkan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              Text('TOTAL: ${formatter.format(kasir.total)}'),
              if (kasir.uangPembeli > 0)
                kasir.uangPembeli < kasir.total
                    ? Text(
                      '❌ Uang kurang: ${formatter.format(kasir.total - kasir.uangPembeli)}',
                      style: const TextStyle(color: Colors.red),
                    )
                    : Text(
                      '✅ Kembalian: ${formatter.format(kasir.kembalian)}',
                      style: const TextStyle(color: Colors.green),
                    ),
              const SizedBox(height: 8),
              Text('🗓 Tanggal: ${dateFormatter.format(DateTime.now())}'),
              Text('🕒 Jam    : ${timeFormatter.format(DateTime.now())}'),
            ],
          ),
        ),
      ),
    );
  }
  }
