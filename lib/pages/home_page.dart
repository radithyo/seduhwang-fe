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
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Halo, $nama',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(admin ? 'Admin' : 'Kasir',
                style: const TextStyle(fontSize: 12, color: Color(0xFFEADFC0))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: halaman[index],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFEADFC0),
        selectedIndex: index,
        onDestinationSelected: (i) {
          setState(() {
            index = i;
          });
        },
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale),
              label: 'Kasir'),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Riwayat'),
          if (admin)
            const NavigationDestination(
                icon: Icon(Icons.local_cafe_outlined),
                selectedIcon: Icon(Icons.local_cafe),
                label: 'Menu'),
          if (admin)
            const NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: 'Kategori'),
        ],
      ),
    );
  }
}
