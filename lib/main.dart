import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/api.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // cek apakah sudah pernah login
  final prefs = await SharedPreferences.getInstance();
  token = prefs.getString('token') ?? '';
  nama = prefs.getString('nama') ?? '';
  role = prefs.getString('role') ?? '';

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Seduhwangi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.brown),
      home: token == '' ? const LoginPage() : const HomePage(),
    );
  }
}
