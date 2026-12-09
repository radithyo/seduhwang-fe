import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List data = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    try {
      String path = role == 'admin' ? '/transactions' : '/orders/my-orders';
      var hasil = await panggilApi('GET', path);
      if (!mounted) return;
      setState(() {
        data = hasil['data'];
      });
    } catch (e) {
      if (!mounted) return;
      pesan(context, e);
    }
    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: kCoklat));
    }
    if (data.isEmpty) {
      return const KosongView(Icons.receipt_long_outlined, 'Belum ada transaksi');
    }

    return RefreshIndicator(
      color: kCoklat,
      onRefresh: ambilData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: data.length,
        itemBuilder: (context, i) {
          var t = data[i];
          String tanggal = DateTime.parse(t['created_at'])
              .toLocal()
              .toString()
              .substring(0, 16);
          bool selesai = t['status'] == 'done';

          return Kartu(
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFF0E6CC),
                  child: Icon(Icons.receipt_long, color: kCoklat),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('#${t['id']}  ${rupiah(t['total_price'])}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                          '$tanggal${t['cashier_name'] != null ? '  •  ${t['cashier_name']}' : ''}',
                          style: const TextStyle(color: kAbu, fontSize: 13)),
                    ],
                  ),
                ),
                Lencana(
                  selesai ? 'Selesai' : '${t['status']}',
                  latar: selesai
                      ? const Color(0xFFE3F4EA)
                      : const Color(0xFFFFF0D6),
                  warnaTeks: selesai
                      ? const Color(0xFF2E7D4F)
                      : const Color(0xFFB7791F),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
