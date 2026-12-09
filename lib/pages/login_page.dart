import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api.dart';
import '../theme.dart';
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
  bool lihat = false;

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
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Kepala berwarna dengan logo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 80, 24, 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [kCoklatGelap, kCoklat],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(36)),
              ),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.local_cafe, size: 44, color: kCoklat),
                  ),
                  SizedBox(height: 16),
                  Text('Seduhwangi',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  SizedBox(height: 4),
                  Text('Aplikasi Kasir',
                      style: TextStyle(fontSize: 14, color: Color(0xFFEADFC0))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(daftar ? 'Buat Akun' : 'Masuk',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: kCoklatGelap)),
                  const SizedBox(height: 16),
                  if (daftar) ...[
                    TextField(
                      controller: namaController,
                      decoration: inputDeco('Nama', Icons.person_outline),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: inputDeco('Email', Icons.email_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: !lihat,
                    decoration: inputDeco(
                      'Password',
                      Icons.lock_outline,
                      IconButton(
                        icon: Icon(
                            lihat ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setState(() {
                            lihat = !lihat;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : kirim,
                      child: loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(daftar ? 'Daftar' : 'Login',
                              style: const TextStyle(fontSize: 16)),
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          daftar = !daftar;
                        });
                      },
                      child: Text(
                          daftar ? 'Sudah punya akun? Login' : 'Belum punya akun? Daftar',
                          style: const TextStyle(color: kCoklat)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
