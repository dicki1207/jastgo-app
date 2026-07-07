# Perbaikan Celah Keamanan & Fitur Profil Jastiper

Kita akan melakukan perbaikan menyeluruh baik di sisi Backend (Laravel) untuk menutup celah keamanan, maupun di sisi Frontend (Flutter) untuk melengkapi fitur Detail dan Profil Jastiper.

## User Review Required

> [!WARNING]
> Saat admin menekan tombol **Banned** pada Jastiper, sistem akan secara otomatis membatalkan SEMUA pesanan aktif (yang belum selesai) di toko tersebut dan membuat riwayat Refund untuk pembeli. Token login mereka juga akan langsung dimatikan paksa (logout otomatis dari aplikasi). Harap konfirmasi apakah alur ini sudah sesuai dengan ekspektasi.

## Proposed Changes

### Backend (Laravel)

#### [NEW] Migration AddDeskripsiToko
- Menambahkan kolom deskripsi_toko (Tipe: Text, Nullable) pada tabel jastipers.

#### [MODIFY] pp/Models/Jastiper.php
- Menambahkan deskripsi_toko ke $fillable.

#### [MODIFY] pp/Http/Controllers/Api/JastiperApiController.php
- Menambahkan fungsi updateProfile agar Jastiper bisa mengubah 
ama_toko, lamat, dan deskripsi_toko.
- Menambahkan validasi is_banned pada fungsi withdraw().

#### [MODIFY] pp/Http/Controllers/Api/AuthController.php
- Menambahkan validasi if (->is_banned) pada googleLogin.

#### [NEW] pp/Http/Middleware/CheckBanned.php
- Middleware baru untuk mengecek status akun di setiap *request* API. Jika di-banned, token langsung dihapus (Logout).

#### [MODIFY] pp/Http/Controllers/Admin/LaporanController.php
- Menambahkan logika Auto-Cancel pesanan, pengembalian stok, pembuatan *invoice* Refund, dan penghapusan token secara paksa ketika Admin menekan tombol "Banned".

---

### Frontend (Flutter)

#### [MODIFY] lib/screens/buyer/jastiper_storefront_screen.dart
- Mengganti teks statis / hardcode "Tentang Toko" dengan jastiper['deskripsi_toko'].
- Mengganti pemanggilan barang palsu (Mock UI) dengan pemanggilan API asli ApiService.getProducts(jastiperId: jastiper['id']) agar barang yang muncul adalah asli milik Jastiper tersebut.

#### [NEW] lib/screens/jastiper/jastiper_edit_profile_screen.dart
- Membuat layar baru di dalam Dashboard Jastiper agar mereka bisa mengedit: Nama Toko, Kota, Alamat Lengkap, dan **Deskripsi Toko**.

#### [MODIFY] lib/screens/jastiper/jastiper_dashboard.dart
- Menambahkan tombol / ikon pengaturan "Profil Toko" yang mengarah ke JastiperEditProfileScreen.

## Verification Plan

### Automated Tests
- Menjalankan lutter analyze untuk memastikan kode frontend aman.

### Manual Verification
- Uji coba tombol "Profil Toko" di Dashboard Jastiper.
- Cek tampilan Detail Jastiper di sisi Pembeli (apakah produk dan deskripsi muncul dengan benar).
- Tes bypass Google Login dengan akun yang di-banned.
- Uji coba fungsi "Banned" oleh Admin untuk memastikan semua pesanan aktif otomatis tercancel dan akun terlogout paksa.
