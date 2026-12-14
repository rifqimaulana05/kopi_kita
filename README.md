# Kopi Kita – Aplikasi Coffee Shop (Flutter + sqflite)

Aplikasi **pemesanan kopi online (pick up)** dengan tampilan hijau–krem: menu, keranjang, pesan untuk diambil
(jam ambil), status pesanan, dan poin member, plus dashboard penjualan.
Data tersimpan di sqlite lokal. Tidak ada login (hanya splash screen).

## Cara menjalankan
Butuh Flutter stable terbaru + emulator Android atau HP.

```bash
flutter create kopi_kita --platforms=android
# salin isi zip ini ke kopi_kita/ (timpa pubspec.yaml dan lib/)
cd kopi_kita
flutter pub get
flutter analyze
flutter run
```
Database lama (versi 1) otomatis dibuat ulang saat app dibuka; tidak perlu uninstall.

## Database (5 tabel)
```
categories <-- menus <-- transaction_items --> transactions --> members
```
Foreign key: `menus.category_id`, `transaction_items.menu_id`, `transaction_items.transaction_id`, `transactions.member_id`.
Database versi lama otomatis dibuat ulang saat app dibuka.

## Halaman (15)
Splash, Beranda/Dashboard, Menu, Detail Menu, Form Menu, Menu Favorit, Keranjang, Pemesanan Pick Up,
Pesanan, Detail Pesanan (status), Profil, Member, Form Member, Kategori, Form Kategori.
Navigasi bawah: Beranda, Menu, Pesanan, Profil.

## Pembagian modul
| Anggota | Modul |
|---|---|
| **Rifqi** | Fondasi (tema, database), Kategori, Member, Profil |
| **Dhiemaz** | Menu + Favorit, Pemesanan pick up (checkout) |
| **Dhyo** | Keranjang, Pesanan + status, Dashboard |

Daftar file, perintah commit, urutan merge, dan checklist uji: lihat **TAMBAHAN_FITUR.md**.

## Pemetaan ke syarat tugas
1. Flutter + Dart, Android: OK
2. Minimal 6 halaman + `NavigationBar`: 15 halaman
3. Dashboard (ringkasan angka dan total nilai): `dashboard_page.dart`
4. sqlite minimal 3 tabel + foreign key: 5 tabel, 4 foreign key
5. CRUD data master: Kategori, Menu, Member (Pesanan: tambah via checkout, lihat, ubah status, hapus)
6. `Form` + `TextFormField` + `validator` (wajib isi, angka valid): form kategori, menu, member, pemesanan
7. Pencarian/filter: Kategori, Menu (+ filter kategori), Member, Pesanan (+ filter status)
8. Dialog konfirmasi hapus; kategori/menu/member yang sudah dipakai tidak bisa dihapus (ada pesan alasan)
9. Pesan saat daftar kosong: semua halaman daftar
10. Struktur folder: `models`, `database`, `services`, `pages` (+ `widgets`, `utils`)
11. Git: tiap anggota commit modulnya sendiri
