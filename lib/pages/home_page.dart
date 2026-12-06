import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';
import 'login_page.dart';
import 'kasir_page.dart';
import 'riwayat_page.dart';
import 'menu_page.dart';
import 'kategori_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    token = '';
    nama = '';
    role = '';
    keranjang.clear();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool admin = role == 'admin';

    List<Widget> halaman = [
      const KasirPage(),
      const RiwayatPage(),
      if (admin) const MenuPage(),
      if (admin) const KategoriPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Halo, $nama'),
        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: halaman[index],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: index,
        onTap: (i) {
          setState(() {
            index = i;
          });
        },
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale), label: 'Kasir'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.receipt), label: 'Riwayat'),
          if (admin)
            const BottomNavigationBarItem(
                icon: Icon(Icons.fastfood), label: 'Menu'),
          if (admin)
            const BottomNavigationBarItem(
                icon: Icon(Icons.category), label: 'Kategori'),
        ],
      ),
    );
  }
}
