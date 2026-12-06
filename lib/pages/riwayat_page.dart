import 'package:flutter/material.dart';
import '../services/api.dart';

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
      return const Center(child: CircularProgressIndicator());
    }
    if (data.isEmpty) {
      return const Center(child: Text('Belum ada transaksi'));
    }

    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, i) {
        var t = data[i];
        String tanggal = DateTime.parse(t['created_at'])
            .toLocal()
            .toString()
            .substring(0, 16);

        return Card(
          child: ListTile(
            title: Text('#${t['id']} - ${rupiah(t['total_price'])}'),
            subtitle: Text('$tanggal  ${t['cashier_name'] ?? ''}'),
            trailing: Text('${t['status']}'),
          ),
        );
      },
    );
  }
}
