import 'package:flutter/material.dart';
import '../services/api.dart';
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
        title: const Text('Hapus menu ini?'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => bukaForm(null),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: menus.length,
        itemBuilder: (context, i) {
          var m = menus[i];
          return ListTile(
            title: Text(m['name']),
            subtitle: Text('${m['category_name']} - ${rupiah(m['price'])}'),
            onTap: () => bukaForm(m),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => hapus(m['id']),
            ),
          );
        },
      ),
    );
  }
}
