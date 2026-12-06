import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool daftar = false;
  bool loading = false;

  Future<void> kirim() async {
    setState(() {
      loading = true;
    });

    try {
      if (daftar) {
        await panggilApi('POST', '/register', {
          'name': namaController.text,
          'email': emailController.text,
          'password': passwordController.text,
        });
        if (!mounted) return;
        pesan(context, 'Daftar berhasil, silakan login');
        setState(() {
          daftar = false;
        });
      } else {
        var hasil = await panggilApi('POST', '/login', {
          'email': emailController.text,
          'password': passwordController.text,
        });

        token = hasil['token'];
        nama = hasil['user']['name'];
        role = hasil['user']['role'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('nama', nama);
        await prefs.setString('role', role);

        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
        return;
      }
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.restaurant, size: 80, color: Colors.brown),
              const Text('Kasir Seduhwangi', style: TextStyle(fontSize: 24)),
              const SizedBox(height: 20),
              if (daftar)
                TextField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : kirim,
                child: Text(loading ? 'Loading...' : (daftar ? 'Daftar' : 'Login')),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    daftar = !daftar;
                  });
                },
                child: Text(daftar ? 'Sudah punya akun' : 'Buat akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
