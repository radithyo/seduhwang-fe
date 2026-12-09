import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api.dart';
import '../theme.dart';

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
  Uint8List? gambarBytes; // untuk pratinjau & upload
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
    if (file != null) {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        gambar = file;
        gambarBytes = bytes;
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

      if (gambar != null && gambarBytes != null) {
        String tipe = 'jpeg';
        if (gambar!.name.toLowerCase().endsWith('.png')) tipe = 'png';
        if (gambar!.name.toLowerCase().endsWith('.webp')) tipe = 'webp';

        request.files.add(http.MultipartFile.fromBytes(
          'image',
          gambarBytes!,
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

  // Kotak pratinjau gambar
  Widget kotakGambar() {
    Widget isi;
    if (gambarBytes != null) {
      isi = Image.memory(gambarBytes!, fit: BoxFit.cover);
    } else if (widget.menu?['image'] != null) {
      isi = Image.network(widget.menu!['image'], fit: BoxFit.cover);
    } else {
      isi = const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 48, color: kKaramel),
          SizedBox(height: 6),
          Text('Ketuk untuk pilih gambar', style: TextStyle(color: kAbu)),
        ],
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: pilihGambar,
      child: Container(
        height: 180,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFF0E6CC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kGaris),
        ),
        child: SizedBox.expand(child: isi),
      ),
    );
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
          kotakGambar(),
          const SizedBox(height: 16),
          TextField(
            controller: namaController,
            decoration: inputDeco('Nama menu', Icons.local_cafe_outlined),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: deskripsiController,
            maxLines: 2,
            decoration: inputDeco('Deskripsi', Icons.notes),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: inputDeco('Harga', Icons.sell_outlined),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: inputDeco('Stok', Icons.inventory_2_outlined),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: inputDeco('Kategori', Icons.category_outlined),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                isExpanded: true,
                isDense: true,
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
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: loading ? null : simpan,
            icon: loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.save_outlined),
            label: Text(loading ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
