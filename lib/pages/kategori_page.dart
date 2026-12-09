import 'package:flutter/material.dart';
import '../services/api.dart';
import '../theme.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  List kategori = [];

  @override
  void initState() {
    super.initState();
    ambilData();
  }

  Future<void> ambilData() async {
    try {
      var hasil = await panggilApi('GET', '/categories');
      if (!mounted) return;
      setState(() {
        kategori = hasil['data'];
      });
    } catch (e) {
      if (!mounted) return;
      pesan(context, e);
    }
  }

  Future<void> form(Map? item) async {
    final namaController = TextEditingController(text: item?['name'] ?? '');
    final deskripsiController =
        TextEditingController(text: item?['description'] ?? '');

    bool? simpan = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(item == null ? 'Tambah Kategori' : 'Edit Kategori'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: inputDeco('Nama', Icons.label_outline),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: deskripsiController,
              decoration: inputDeco('Deskripsi', Icons.notes),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (simpan != true) return;

    try {
      var data = {
        'name': namaController.text,
        'description': deskripsiController.text,
      };
      if (item == null) {
        await panggilApi('POST', '/categories', data);
      } else {
        await panggilApi('PUT', '/categories/${item['id']}', data);
      }
      ambilData();
    } catch (e) {
      if (!mounted) return;
      pesan(context, e);
    }
  }

  Future<void> hapus(int id) async {
    bool? yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus kategori ini?'),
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
      await panggilApi('DELETE', '/categories/$id');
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
        onPressed: () => form(null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
      body: kategori.isEmpty
          ? const KosongView(Icons.category_outlined, 'Belum ada kategori')
          : RefreshIndicator(
              color: kCoklat,
              onRefresh: ambilData,
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 90),
                itemCount: kategori.length,
                itemBuilder: (context, i) {
                  var k = kategori[i];
                  String desk = k['description'] ?? '';
                  return Kartu(
                    onTap: () => form(k),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFF0E6CC),
                          child: Icon(Icons.category, color: kCoklat),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(k['name'],
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                              if (desk.isNotEmpty)
                                Text(desk,
                                    style: const TextStyle(
                                        color: kAbu, fontSize: 13)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Color(0xFFC0392B)),
                          onPressed: () => hapus(k['id']),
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
