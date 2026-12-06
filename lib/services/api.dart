import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// emulator Android: 10.0.2.2
// web: localhost
// HP asli: IP laptop
const String baseUrl = 'https://seduhwangi-qrgv-three.vercel.app/api';

String token = '';
String nama = '';
String role = '';

// isi keranjang: id menu -> jumlah
Map<int, int> keranjang = {};

Future<dynamic> panggilApi(String method, String path,
    [Map<String, dynamic>? data]) async {
  var request = http.Request(method, Uri.parse('$baseUrl$path'));
  request.headers['Content-Type'] = 'application/json';
  if (token != '') {
    request.headers['Authorization'] = 'Bearer $token';
  }
  if (data != null) {
    request.body = jsonEncode(data);
  }

  var kirim = await request.send().timeout(const Duration(seconds: 20));
  var response = await http.Response.fromStream(kirim);
  var hasil = jsonDecode(response.body);

  if (response.statusCode >= 400) {
    throw Exception(hasil['message']);
  }
  return hasil;
}

void pesan(BuildContext context, Object teks) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(teks.toString().replaceFirst('Exception: ', ''))),
  );
}

String rupiah(dynamic angka) {
  String s = double.parse(angka.toString()).round().toString();
  String hasil = '';
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      hasil += '.';
    }
    hasil += s[i];
  }
  return 'Rp $hasil';
}
