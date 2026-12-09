import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme.dart';
import 'form_menu_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  List menus = [];

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    try {
      var hasil = await panggilApi('GET', '/menus');
      if (!mounted) return;
      setState(() {
        menus = hasil['data'];
      });
    } catch (e) {
      if (!mounted) return;
      pesan(context, e);
    }
  }

  Future<void> bukaForm(Map? menu) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormMenuPage(menu: menu)),
    );
    ambilData();
  }

  Future<void> hapus(int id) async {
    bool? yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus menu ini?'),
        content: const Text('Menu yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                const Text('Hapus', style: TextStyle(color: Color(0xFFC0392B))),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await panggilApi('DELETE', '/menus/$id');
      ambilData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kKrem,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kCoklat,
        foregroundColor: Colors.white,
        onPressed: () => bukaForm(null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: menus.isEmpty
          ? const KosongView(Icons.local_cafe_outlined, 'Belum ada menu')
          : RefreshIndicator(
              color: kCoklat,
              onRefresh: ambilData,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 90),
                itemCount: menus.length,
                itemBuilder: (context, i) {
                  var m = menus[i];
                  return Kartu(
                    onTap: () => bukaForm(m),
                    child: Row(
                      children: [
                        GambarMenu(m['image'], ukuran: 60),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m['name'],
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('${m['category_name']}  •  stok ${m['stock']}',
                                  style: const TextStyle(
                                      color: kAbu, fontSize: 13)),
                              Text(rupiah(m['price']),
                                  style: const TextStyle(
                                      color: kCoklat,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Color(0xFFC0392B)),
                          onPressed: () => hapus(m['id']),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
