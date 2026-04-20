import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/drawer.dart';
import 'package:provider/provider.dart';
import '../../utils/formatter.dart';
import '../models/transaksilog_model.dart';
import '../routes/logselling_provider.dart';

class LogSellingScreen extends StatefulWidget {
  const LogSellingScreen({super.key});

  @override
  State<LogSellingScreen> createState() => _LogSellingScreenState();
}

class _LogSellingScreenState extends State<LogSellingScreen> {
  int? _selectedIndex; // Untuk menyimpan index item yang dipilih

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final logProvider = Provider.of<LogTransaksiProvider>(context);
    final logs = logProvider.logs;

    return Scaffold(
      appBar: AppBar(title: const Text('Log Penjualan')),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Bagian ListView untuk log selling
          Expanded(
            flex: 2,
            child:
                logs.isEmpty
                    ? const Center(child: Text('Belum ada transaksi selesai.'))
                    : ListView.builder(
                      itemCount: logs.length,
                      itemBuilder: (_, i) {
                        final log = logs[i];
                        return Card(
                          child: ListTile(
                            title: Text('🧾 Transaksi ${i + 1}'),
                            subtitle: Text(
                              '${dateFormatter.format(log.tanggal)} - ${timeFormatter.format(log.tanggal)}',
                            ),
                            trailing: Text(formatter.format(log.total)),
                            onTap: () {
                              setState(() {
                                _selectedIndex = i;
                              });
                            },
                          ),
                        );
                      },
                    ),
          ),
          const Divider(height: 1),
          // Bagian Container untuk detail transaksi
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(top: BorderSide(color: Colors.grey)),
              ),
              child: _buildDetailContent(logs),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailContent(List<TransaksiLog> logs) {
    if (logs.isEmpty) {
      return const Center(child: Text('Belum ada data log selling'));
    }

    if (_selectedIndex == null) {
      return const Center(child: Text('Pilih transaksi untuk melihat detail'));
    }

    final log = logs[_selectedIndex!];
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian kiri untuk informasi transaksi
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nama Staff : ${log.staffName}'),
                  Text('Tanggal      : ${dateFormatter.format(log.tanggal)}'),
                  const SizedBox(height: 8),
                  Text('Waktu        : ${timeFormatter.format(log.tanggal)}'),
                  const Divider(),
                  Text('Total          : ${formatter.format(log.total)}'),
                  const SizedBox(height: 8),
                  Text('Uang         : ${formatter.format(log.uangPembeli)}'),
                  const SizedBox(height: 8),
                  Text('Kembalian : ${formatter.format(log.kembalian)}'),
                ],
              ),
            ),

            const VerticalDivider(width: 20),

            // Bagian kanan untuk daftar item
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daftar Item:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...log.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        '• ${item.nama} (${item.qty} pcs): ${formatter.format(item.subtotal)}',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
