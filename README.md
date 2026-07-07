<div align="center">
  <h1>📱 JastGo - Mobile App (Flutter)</h1>
  <p>Aplikasi Mobile Jasa Titip untuk Pembeli & Jastiper</p>
</div>

---

## 📌 Deskripsi Proyek
**JastGo App** adalah sisi *frontend mobile* (aplikasi HP) dari ekosistem **JastGo**. Dibangun menggunakan framework **Flutter**, aplikasi ini menyediakan dua tampilan/peran sekaligus dalam satu aplikasi:
1. **Pembeli (Buyer):** Mencari produk, memasukkan ke keranjang, *checkout*, melakukan pembayaran, dan melacak status pesanan.
2. **Penyedia Jastip (Jastiper):** Menerima pesanan masuk, memproses pengiriman, memasukkan resi, dan memantau saldo pendapatan Jastip.

Aplikasi ini wajib dihubungkan ke [JastGo Backend (Laravel)](https://github.com/dicki1207/jastgo-backend) melalui REST API agar bisa berfungsi.

---

## 🛠️ Persyaratan Sistem (Prerequisites)
Sebelum menjalankan proyek ini, pastikan komputer/laptop Anda sudah terinstal:
- **Flutter SDK** (Versi stabil terbaru)
- **Dart SDK**
- **Android Studio** atau **VS Code** dengan ekstensi Flutter & Dart
- **Emulator Android** atau **HP Fisik** yang terhubung dengan USB Debugging.

---

## 🚀 Panduan Instalasi (Step-by-Step)

Ikuti langkah-langkah di bawah ini untuk menjalankan aplikasi JastGo:

### 1. Clone Repository
Buka terminal dan ketikkan perintah berikut:
```bash
git clone https://github.com/dicki1207/jastgo-app.git
cd jastgo-app
```

### 2. Dapatkan Library & Packages
Jalankan perintah ini untuk mengunduh semua *dependencies* (paket) yang dibutuhkan oleh aplikasi:
```bash
flutter pub get
```

### 3. Konfigurasi Alamat API (Penting!)
Aplikasi JastGo perlu berkomunikasi dengan server/backend Laravel. 
Buka file konfigurasi API yang terletak di: `lib/services/api_service.dart`

Cari baris yang mengatur `baseUrl` dan ubah IP Address-nya menjadi **IP Address WiFi komputer Anda** saat ini. Contohnya:
```dart
// GANTI ANGKA 192.168.x.x DI BAWAH INI DENGAN IP LAPTOP ANDA
static const String baseUrl = 'http://192.168.1.10:8000/api'; 
```
> **Catatan:** Jangan gunakan `127.0.0.1` atau `localhost`, karena Emulator/HP Android tidak akan bisa membacanya (localhost bagi HP adalah mesin HP itu sendiri).

### 4. Jalankan Aplikasi (Run)
Pastikan Emulator Android sudah menyala, atau HP Anda sudah terhubung ke laptop dengan opsi *USB Debugging* aktif. Kemudian jalankan:
```bash
flutter run
```

Tunggu beberapa saat (khususnya jika ini kali pertama Anda me-*run* Flutter, karena proses *build* akan mengunduh gradle Gradle dsb.), dan aplikasi JastGo akan otomatis terbuka di layar HP/Emulator Anda! 🎉

---

## 🎨 Tampilan UI / UX
Aplikasi ini sudah dilengkapi dengan desain UI modern yang mendukung warna yang memukau, gradasi premium, serta animasi transisi yang mulus demi kenyamanan pengguna (*user experience*).

---
<div align="center">
  <i>Dibuat dengan ❤️ untuk proyek JastGo</i>
</div>
