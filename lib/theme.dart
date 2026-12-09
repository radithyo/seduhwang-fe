import 'package:flutter/material.dart';

// Warna utama bertema kopi
const kCoklat = Color(0xFF6B1F2A);
const kCoklatGelap = Color(0xFF3F1219);
const kKrem = Color(0xFFF7F1E3);
const kKaramel = Color(0xFFB8903D);
const kAbu = Color(0xFF7A6A5E);
const kGaris = Color(0xFFE0D4BC);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'serif',
    colorSchemeSeed: kCoklat,
    scaffoldBackgroundColor: kKrem,
    appBarTheme: const AppBarTheme(
      backgroundColor: kCoklat,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kCoklat,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

// Gaya kolom isian
InputDecoration inputDeco(String label, [IconData? icon, Widget? suffix]) {
  OutlineInputBorder garis(Color warna, [double lebar = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: warna, width: lebar),
      );
  return InputDecoration(
    labelText: label,
    prefixIcon: icon == null ? null : Icon(icon, color: kAbu),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    border: garis(kGaris),
    enabledBorder: garis(kGaris),
    focusedBorder: garis(kCoklat, 2),
  );
}

// Kartu putih membulat dengan bayangan lembut
class Kartu extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Kartu({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
      ),
    );
  }
}

// Label kecil berwarna (stok, status)
class Lencana extends StatelessWidget {
  final String teks;
  final Color latar;
  final Color warnaTeks;
  const Lencana(this.teks,
      {super.key, required this.latar, required this.warnaTeks});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: latar, borderRadius: BorderRadius.circular(8)),
      child: Text(teks,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: warnaTeks)),
    );
  }
}

// Gambar menu (jika tidak ada, tampil ikon kopi)
class GambarMenu extends StatelessWidget {
  final String? url;
  final double ukuran;
  const GambarMenu(this.url, {super.key, this.ukuran = 64});

  Widget _kosong() => Container(
        width: ukuran,
        height: ukuran,
        color: const Color(0xFFF0E6CC),
        child: const Icon(Icons.local_cafe, color: kKaramel),
      );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url == null
          ? _kosong()
          : Image.network(url!,
              width: ukuran,
              height: ukuran,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => _kosong()),
    );
  }
}

// Tampilan saat data kosong
class KosongView extends StatelessWidget {
  final IconData ikon;
  final String teks;
  const KosongView(this.ikon, this.teks, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 64, color: kKaramel),
          const SizedBox(height: 8),
          Text(teks, style: const TextStyle(color: kAbu, fontSize: 16)),
        ],
      ),
    );
  }
}
