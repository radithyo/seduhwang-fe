import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api.dart';

class FormMenuPage extends StatefulWidget {
  final Map? menu;

  const FormMenuPage({super.key, this.menu});

  @override
  State<FormMenuPage> createState() => _FormMenuPageState();
}

class _FormMenuPageState extends State<FormMenuPage> {
  final namaController = TextEditingController();
  final deskripsiController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();

  List kategori = [];
  int? kategoriId;
  XFile? gambar;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.menu != null) {
      namaController.text = widget.menu!['name'];
      deskripsiController.text = widget.menu!['description'] ?? '';
      hargaController.text =
          double.parse(widget.menu!['price'].toString()).round().toString();
      stokController.text = widget.menu!['stock'].toString();
      kategoriId = widget.menu!['category_id'];
    }
    ambilKategori();
  }

  Future<void> ambilKategori() async {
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

  Future<void> pilihGambar() async {
    var file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      imageQuality: 80,
    );
    if (file != null && mounted) {
      setState(() {
        gambar = file;
      });
    }
  }

  Future<void> simpan() async {
    if (namaController.text.isEmpty ||
        kategoriId == null ||
        hargaController.text.isEmpty ||
        stokController.text.isEmpty) {
      pesan(context, 'Lengkapi dulu datanya');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      String url = '$baseUrl/menus';
      String method = 'POST';
      if (widget.menu != null) {
        url = '$url/${widget.menu!['id']}';
        method = 'PUT';
      }

      // pakai multipart karena ada upload gambar
      var request = http.MultipartRequest(method, Uri.parse(url));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['name'] = namaController.text;
      request.fields['description'] = deskripsiController.text;
      request.fields['price'] = hargaController.text;
      request.fields['stock'] = stokController.text;
      request.fields['category_id'] = kategoriId.toString();

      if (gambar != null) {
        String tipe = 'jpeg';
        if (gambar!.name.toLowerCase().endsWith('.png')) tipe = 'png';
        if (gambar!.name.toLowerCase().endsWith('.webp')) tipe = 'webp';

        request.files.add(http.MultipartFile.fromBytes(
          'image',
          await gambar!.readAsBytes(),
          filename: gambar!.name,
          contentType: MediaType('image', tipe),
        ));
      }

      var response = await request.send();
      if (!mounted) return;

      if (response.statusCode < 300) {
        Navigator.pop(context);
        return;
      }
      pesan(context, 'Gagal menyimpan (${response.statusCode})');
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.menu == null ? 'Tambah Menu' : 'Edit Menu'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: namaController,
            decoration: const InputDecoration(labelText: 'Nama menu'),
          ),
          TextField(
            controller: deskripsiController,
            decoration: const InputDecoration(labelText: 'Deskripsi'),
          ),
          TextField(
            controller: hargaController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Harga'),
          ),
          TextField(
            controller: stokController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Stok'),
          ),
          const SizedBox(height: 10),
          DropdownButton<int>(
            isExpanded: true,
            hint: const Text('Pilih kategori'),
            value: kategori.any((k) => k['id'] == kategoriId)
                ? kategoriId
                : null,
            items: kategori.map((k) {
              return DropdownMenuItem<int>(
                value: k['id'],
                child: Text(k['name']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                kategoriId = value;
              });
            },
          ),
          OutlinedButton(
            onPressed: pilihGambar,
            child: Text(gambar == null ? 'Pilih gambar' : gambar!.name),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: loading ? null : simpan,
            child: Text(loading ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
