import 'package:flutter/material.dart';
import '../services/api.dart';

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
        title: Text(item == null ? 'Tambah Kategori' : 'Edit Kategori'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            TextField(
              controller: deskripsiController,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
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
        title: const Text('Hapus kategori ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => form(null),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: kategori.length,
        itemBuilder: (context, i) {
          var k = kategori[i];
          return ListTile(
            title: Text(k['name']),
            subtitle: Text(k['description'] ?? ''),
            onTap: () => form(k),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => hapus(k['id']),
            ),
          );
        },
      ),
    );
  }
}
