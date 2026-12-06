# Seduhwangi Kasir (Flutter)

Butuh Flutter 3.35 atau lebih baru.

## Menjalankan
1. Jalankan backend (port 3000).
2. Di folder ini:

       flutter create . --platforms=android,ios,web
       flutter pub get
       flutter run

   `flutter create .` membuat folder android/ios/web; kode di lib/ tidak ditimpa.
   Jika muncul test/widget_test.dart bawaan, hapus saja.

## Alamat API
Default: emulator Android `http://10.0.2.2:3000`, lainnya `http://localhost:3000`.
HP fisik atau server online:

    flutter run --dart-define=API_URL=http://192.168.1.10:3000

(tanpa `/api` di belakang)

## Sebelum build rilis
- Android: tambahkan di android/app/src/main/AndroidManifest.xml
  `<uses-permission android:name="android.permission.INTERNET"/>`
- iOS: tambahkan `NSPhotoLibraryUsageDescription` di ios/Runner/Info.plist

## Akun admin
Register membuat akun biasa. Untuk admin, ubah di database:

    UPDATE users SET role = 'admin' WHERE email = 'emailmu@contoh.com';

## Batasan (mengikuti backend)
- Uang diterima dan kembalian hanya tampil di struk, tidak disimpan.
- Riwayat tidak menampilkan rincian item (belum ada endpoint-nya).
