import 'package:flutter/material.dart';
import '../services/api.dart';

class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  List menus = [];
  bool loading = true;
  bool menyimpan = false;

  @override
  void initState() {
    super.initState();
    ambilMenu();
  }

  Future<void> ambilMenu() async {
    try {
      var hasil = await panggilApi('GET', '/menus');
      if (!mounted) return;
      setState(() {
        menus = hasil['data'];
        // samakan keranjang dengan stok terbaru
        for (var id in keranjang.keys.toList()) {
          var cocok = menus.where((m) => m['id'] == id);
          if (cocok.isEmpty || cocok.first['stock'] <= 0) {
            keranjang.remove(id);
          } else if (keranjang[id]! > cocok.first['stock']) {
            keranjang[id] = cocok.first['stock'];
          }
        }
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

  int hitungTotal() {
    int total = 0;
    for (var m in menus) {
      int jumlah = keranjang[m['id']] ?? 0;
      total += double.parse(m['price'].toString()).round() * jumlah;
    }
    return total;
  }

  Future<void> bayar() async {
    int total = hitungTotal();
    final uangController = TextEditingController();

    int? uang = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Total ${rupiah(total)}'),
        content: TextField(
          controller: uangController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Uang diterima'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(
                context, int.tryParse(uangController.text) ?? 0),
            child: const Text('Bayar'),
          ),
        ],
      ),
    );

    if (uang == null || !mounted) return;
    if (uang < total) {
      pesan(context, 'Uang kurang');
      return;
    }

    setState(() {
      menyimpan = true;
    });

    try {
      List items = [];
      keranjang.forEach((id, jumlah) {
        items.add({'menu_id': id, 'quantity': jumlah});
      });

      var hasil = await panggilApi('POST', '/transactions', {'items': items});
      keranjang.clear();
      if (!mounted) return;

      int totalServer =
          double.parse(hasil['data']['total_price'].toString()).round();

      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Transaksi Berhasil'),
          content: Text('Total: ${rupiah(totalServer)}\n'
              'Tunai: ${rupiah(uang)}\n'
              'Kembalian: ${rupiah(uang - totalServer)}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      pesan(context, '$e. Cek riwayat dulu sebelum coba lagi.');
    }

    if (!mounted) return;
    setState(() {
      menyimpan = false;
    });
    ambilMenu();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: menus.length,
            itemBuilder: (context, i) {
              var m = menus[i];
              int id = m['id'];
              int jumlah = keranjang[id] ?? 0;

              return Card(
                child: ListTile(
                  leading: m['image'] != null
                      ? Image.network(m['image'], width: 50, fit: BoxFit.cover)
                      : const Icon(Icons.fastfood),
                  title: Text(m['name']),
                  subtitle: Text('${rupiah(m['price'])} - stok ${m['stock']}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: jumlah == 0 || menyimpan
                            ? null
                            : () {
                                setState(() {
                                  if (jumlah == 1) {
                                    keranjang.remove(id);
                                  } else {
                                    keranjang[id] = jumlah - 1;
                                  }
                                });
                              },
                      ),
                      Text('$jumlah'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: jumlah >= m['stock'] || menyimpan
                            ? null
                            : () {
                                setState(() {
                                  keranjang[id] = jumlah + 1;
                                });
                              },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total: ${rupiah(hitungTotal())}',
                  style: const TextStyle(fontSize: 18)),
              ElevatedButton(
                onPressed: keranjang.isEmpty || menyimpan ? null : bayar,
                child: Text(menyimpan ? 'Menyimpan...' : 'Bayar'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
