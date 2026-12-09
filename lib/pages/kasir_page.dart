import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme.dart';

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

  int hitungItem() {
    int n = 0;
    for (var j in keranjang.values) {
      n += j;
    }
    return n;
  }

  Future<void> bayar() async {
    int total = hitungTotal();
    final uangController = TextEditingController();

    int? uang = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Bayar',
                style: TextStyle(fontSize: 14, color: kAbu)),
            Text(rupiah(total),
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kCoklat)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: uangController,
              keyboardType: TextInputType.number,
              decoration: inputDeco('Uang diterima', Icons.payments_outlined),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Uang pas'),
                  onPressed: () => uangController.text = '$total',
                ),
                ActionChip(
                  label: const Text('50.000'),
                  onPressed: () => uangController.text = '50000',
                ),
                ActionChip(
                  label: const Text('100.000'),
                  onPressed: () => uangController.text = '100000',
                ),
              ],
            ),
          ],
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
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Column(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF2E9E5B), size: 56),
              SizedBox(height: 8),
              Text('Transaksi Berhasil',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _baris('Total', rupiah(totalServer)),
              _baris('Tunai', rupiah(uang)),
              const Divider(),
              _baris('Kembalian', rupiah(uang - totalServer), tebal: true),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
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

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    final gaya = TextStyle(
        fontSize: tebal ? 18 : 15,
        fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
        color: tebal ? kCoklat : Colors.black87);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(kiri, style: gaya), Text(kanan, style: gaya)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: kCoklat));
    }

    return Column(
      children: [
        Expanded(
          child: menus.isEmpty
              ? const KosongView(Icons.local_cafe_outlined, 'Belum ada menu')
              : RefreshIndicator(
                  color: kCoklat,
                  onRefresh: ambilMenu,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: menus.length,
                    itemBuilder: (context, i) {
                      var m = menus[i];
                      int id = m['id'];
                      int jumlah = keranjang[id] ?? 0;
                      int stok = m['stock'];
                      bool habis = stok <= 0;

                      return Kartu(
                        child: Row(
                          children: [
                            GambarMenu(m['image'], ukuran: 68),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m['name'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(rupiah(m['price']),
                                      style: const TextStyle(
                                          color: kCoklat,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  habis
                                      ? const Lencana('Habis',
                                          latar: Color(0xFFFDE4E1),
                                          warnaTeks: Color(0xFFC0392B))
                                      : Lencana('Stok $stok',
                                          latar: stok <= 5
                                              ? const Color(0xFFFFF0D6)
                                              : const Color(0xFFE3F4EA),
                                          warnaTeks: stok <= 5
                                              ? const Color(0xFFB7791F)
                                              : const Color(0xFF2E7D4F)),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (jumlah > 0) ...[
                                  IconButton(
                                    icon: const Icon(
                                        Icons.remove_circle_outline,
                                        color: kCoklat),
                                    onPressed: menyimpan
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
                                  Text('$jumlah',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                                ],
                                IconButton(
                                  icon: const Icon(Icons.add_circle,
                                      color: kCoklat),
                                  onPressed: jumlah >= stok || menyimpan
                                      ? null
                                      : () {
                                          setState(() {
                                            keranjang[id] = jumlah + 1;
                                          });
                                        },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
        // Bar total di bawah
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 12,
                  offset: Offset(0, -3)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${hitungItem()} item',
                        style: const TextStyle(color: kAbu, fontSize: 13)),
                    Text(rupiah(hitungTotal()),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: kCoklatGelap)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: keranjang.isEmpty || menyimpan ? null : bayar,
                icon: const Icon(Icons.shopping_cart_checkout),
                label: Text(menyimpan ? 'Menyimpan...' : 'Bayar'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
