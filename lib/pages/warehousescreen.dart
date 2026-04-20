import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/user_model.dart';
// ignore: unused_import
import 'package:flutter_application_1/routes/user_provider.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../routes/auth_provider.dart';
import '../routes/cashier_provider.dart';
import '../utils/formatter.dart';

class GudangScreen extends StatefulWidget {
  const GudangScreen({super.key});

  @override
  State<GudangScreen> createState() => _GudangScreenState();
}

class _GudangScreenState extends State<GudangScreen> {
  List<DropdownMenuItem<String>> _buildKategoriItems(BuildContext context) {
    return Item.getCategories(context).map((kategori) {
      return DropdownMenuItem<String>(
        value: kategori['value'] as String,
        child: Text('${kategori['icon']} ${kategori['label']}'),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final kasir = Provider.of<KasirProvider>(context);
    final authProvider = Provider.of<AuthState>(context);
    final currentUser = authProvider.currentUser;
    final sortedBarang = [...kasir.daftarBarang]..sort((a, b) {
      final isALow = a.stokAvailable < 10 ? 0 : 1;
      final isBLow = b.stokAvailable < 10 ? 0 : 1;
      return isALow.compareTo(isBLow);
    });

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Gudang Barang')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _buildHeaderRow(),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: sortedBarang.length,
                itemBuilder: (context, index) {
                  final item = sortedBarang[index];
                  final isLowStock = item.stokAvailable < 10;

                  return Dismissible(
                    key: Key(item.nama), // pastikan key unik
                    direction:
                        DismissDirection.horizontal, // swipe dari kanan ke kiri
                    background: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        color: Colors.red[300],
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                    ),
                    onDismissed: (direction) {
                      final removedItem = item;
                      final realIndex = Provider.of<KasirProvider>(
                        context,
                        listen: false,
                      ).daftarBarang.indexOf(item);
                      _hapusBarang(context, realIndex, removedItem);
                    },
                    child: Card(
                      color: isLowStock ? Colors.red[100] : null,
                      child: ListTile(
                        title: Text(
                          item.nama,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.getKategoriInfo(context)['label']} ${item.getKategoriInfo(context)['icon']}',
                            ),
                            Text(formatter.format(item.harga)),
                            // Tampilkan user yang menambahkan barang
                            if (item.addedBy != null)
                              Text('Ditambahkan oleh: ${item.addedBy}'),
                            // Tampilkan user yang melakukan restok terakhir
                            if (item.restockedBy != null && item.restockedBy!.isNotEmpty)
                              Text('Direstok oleh: ${item.restockedBy}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Stok: ${item.stokAvailable}\nTerjual: ${item.stokTerjual}',
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed:
                                  () => _showEditBarangDialog(context, item, currentUser),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormTambahBarang(context, currentUser),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween, // Mengatur jarak antar item
      children: const [
        SizedBox(width: 25), // Jarak di sisi kiri
        Expanded(
          flex: 3,
          child: Text('Barang', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        // Hapus SizedBox(width: 1100) yang menyebabkan overload
        Expanded(
          flex: 4,
          child: Text(
            'Info Stok',
            style: TextStyle(fontWeight: FontWeight.bold),
            textAlign:
                TextAlign
                    .right, // Rata kanan agar sejajar dengan info stok di bawahnya
          ),
        ),
        SizedBox(width: 8), // Jarak di sisi kanan
      ],
    );
  }

  void _showFormTambahBarang(BuildContext context, User? currentUser) {
    final kasir = Provider.of<KasirProvider>(context, listen: false);
    final namaController = TextEditingController();
    final hargaController = TextEditingController();
    final stokController = TextEditingController();
    String? kategoriDipilih;

    // Inisialisasi dengan kategori pertama yang valid
    final validCategories = Item.getCategories(context);
    if (validCategories.isNotEmpty) {
      kategoriDipilih = validCategories.first['value'] as String?;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (context) => Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: StatefulBuilder(
              builder:
                  (context, setState) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        const Text(
                          'Tambah Barang Baru',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Barang',
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: kategoriDipilih,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                          ),
                          items: _buildKategoriItems(context),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => kategoriDipilih = val);
                            }
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Pilih kategori';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),
                        TextField(
                          controller: hargaController,
                          decoration: const InputDecoration(
                            labelText: 'Harga Satuan',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: stokController,
                          decoration: const InputDecoration(
                            labelText: 'Jumlah Stok Awal',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            // Validasi kategori
                            if (kategoriDipilih == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Pilih kategori terlebih dahulu',
                                  ),
                                ),
                              );
                              return;
                            }

                            // Validasi lainnya
                            final nama = namaController.text.trim();
                            final harga =
                                int.tryParse(hargaController.text) ?? 0;
                            final stok = int.tryParse(stokController.text) ?? 0;

                            if (nama.isEmpty || harga <= 0 || stok <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Isi semua field dengan benar'),
                                ),
                              );
                              return;
                            }

                            // Pastikan kategori valid
                            if (!validCategories.any(
                              (cat) => cat['value'] == kategoriDipilih,
                            )) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Kategori tidak valid')),
                              );
                              return;
                            }

                            // Tambahkan barang baru
                            kasir.buatBarangBaru(
                              context: context,
                              nama: nama,
                              kategori: kategoriDipilih!,
                              harga: harga,
                              stok: stok,
                              addedBy: currentUser?.username ?? 'Unknown',
                            );

                            Navigator.pop(context);
                          },
                          child: const Text('Add New Barang'),
                        ),
                      ],
                    ),
                  ),
            ),
          ),
    );
  }

  void _showEditBarangDialog(BuildContext context, Item item, User? currentUser) {
    final namaController = TextEditingController(text: item.nama);
    final hargaController = TextEditingController(text: item.harga.toString());
    final stokController = TextEditingController(text: '0');
    String kategoriDipilih = item.kategori;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Barang'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(labelText: 'Nama'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: kategoriDipilih,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: _buildKategoriItems(context),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => kategoriDipilih = val);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: hargaController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Harga Satuan',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: stokController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tambah Stok',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final newNama = namaController.text.trim();
                final newKategori = kategoriDipilih;
                final newHarga =
                    int.tryParse(hargaController.text) ?? item.harga;
                final tambahanStok = int.tryParse(stokController.text) ?? 0;

                // Validasi input
                if (newNama.isEmpty || newHarga <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama dan harga harus valid')),
                  );
                  return;
                }

                // Validasi kategori
                final validCategories = Item.getCategories(context);
                if (!validCategories.any(
                  (cat) => cat['value'] == newKategori,
                )) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kategori tidak valid')),
                  );
                  return;
                }

                // Update item secara langsung
                item.nama = newNama;
                item.kategori = newKategori;
                item.harga = newHarga;
                item.stokAvailable += tambahanStok;
                item.restockedBy = currentUser?. username ?? 'Unknown';

                Navigator.pop(context);

                // Tampilkan feedback
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Barang berhasil diperbarui')),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _hapusBarang(BuildContext context, int index, Item removedItem) {
    final kasir = Provider.of<KasirProvider>(context, listen: false);
    kasir.daftarBarang.removeAt(index);
    setState(() {});

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: const Text('Barang dihapus dari gudang!'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            kasir.daftarBarang.insert(index, removedItem);
            setState(() {});
          },
        ),
      ),
    );
  }
}
