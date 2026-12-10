# Kopi Kita – Aplikasi Coffee Shop (Flutter + sqflite)

Aplikasi manajemen coffee shop dengan tampilan hijau–krem: kelola kategori & menu, favorit,
keranjang multi-item, checkout jadi transaksi, dan dashboard penjualan.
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

## Database (4 tabel)
```
categories  <──  menus (category_id)  <──  transaction_items (menu_id)
                                           transaction_items (transaction_id) ──>  transactions
```
`menus.is_favorite` menyimpan menu favorit. Item transaksi ikut terhapus bila transaksi dihapus (CASCADE).

## Halaman (12)
Splash, Beranda/Dashboard, Menu, Detail Menu, Form Menu, Menu Favorit, Keranjang (checkout),
Pesanan, Detail Pesanan, Profil + Poin, Kategori, Form Kategori. Navigasi bawah: Beranda, Menu, Pesanan, Profil.

## Pembagian modul
| Anggota | Modul | File |
|---|---|---|
| **Rifqi** | Fondasi + Kategori + Profil/Poin | `pubspec.yaml`, `lib/main.dart`, `lib/utils/*`, `lib/widgets/*`, `lib/services/cart_service.dart`, `lib/database/database_helper.dart`, `lib/database/category_dao.dart`, `lib/models/category.dart`, `lib/pages/splash_page.dart`, `home_page.dart`, `profile_page.dart`, `category_page.dart`, `category_form_page.dart` |
| **Dhiemaz** | Menu + Favorit | `lib/database/menu_dao.dart`, `lib/models/menu_item.dart`, `lib/pages/menu_page.dart`, `menu_detail_page.dart`, `menu_form_page.dart`, `wishlist_page.dart` |
| **Dhyo** | Keranjang/Checkout + Pesanan + Dashboard | `lib/database/transaction_dao.dart`, `lib/database/dashboard_dao.dart`, `lib/models/transaction_record.dart`, `lib/models/transaction_line.dart`, `lib/pages/cart_page.dart`, `transaction_page.dart`, `transaction_detail_page.dart`, `dashboard_page.dart` |

Catatan: halaman saling memanggil (mis. dashboard membuka detail menu, tombol keranjang membuka halaman keranjang),
jadi app baru bisa dijalankan setelah ketiga modul ter-merge. Urutan merge yang disarankan: Rifqi → Dhiemaz → Dhyo.

### Contoh commit
```bash
# Rifqi
git add pubspec.yaml lib/main.dart lib/utils lib/widgets lib/services lib/database/database_helper.dart
git commit -m "feat(core): tema, database sqlite, widget bersama, dan keranjang"
git add lib/models/category.dart lib/database/category_dao.dart lib/pages/category_page.dart lib/pages/category_form_page.dart
git commit -m "feat(kategori): CRUD kategori dengan pencarian dan validasi hapus"
git add lib/pages/splash_page.dart lib/pages/home_page.dart lib/pages/profile_page.dart
git commit -m "feat(profil): splash, navigasi bawah, profil dan poin"

# Dhiemaz
git add lib/models/menu_item.dart lib/database/menu_dao.dart lib/pages/menu_page.dart lib/pages/menu_form_page.dart lib/pages/menu_detail_page.dart
git commit -m "feat(menu): CRUD menu, pencarian, filter kategori, detail"
git add lib/pages/wishlist_page.dart
git commit -m "feat(favorit): daftar menu favorit"

# Dhyo
git add lib/models/transaction_record.dart lib/models/transaction_line.dart lib/database/transaction_dao.dart lib/pages/cart_page.dart
git commit -m "feat(keranjang): keranjang multi-item dan checkout"
git add lib/pages/transaction_page.dart lib/pages/transaction_detail_page.dart
git commit -m "feat(pesanan): riwayat pesanan, pencarian, detail, hapus"
git add lib/database/dashboard_dao.dart lib/pages/dashboard_page.dart
git commit -m "feat(dashboard): ringkasan angka, menu populer, transaksi terbaru"
```

## Pemetaan ke syarat tugas
1. Flutter + Dart, Android: ✔
2. Minimal 6 halaman + `NavigationBar`: 12 halaman
3. Dashboard (ringkasan angka dan total nilai): `dashboard_page.dart`
4. sqlite minimal 3 tabel + foreign key: 4 tabel, 3 foreign key
5. CRUD data master: Kategori dan Menu (Pesanan: tambah via checkout, lihat, hapus)
6. `Form` + `TextFormField` + `validator` (wajib isi, angka valid): form kategori, menu, dan checkout
7. Pencarian/filter: Kategori, Menu (+ filter kategori), Pesanan
8. Dialog konfirmasi hapus; kategori yang dipakai menu dan menu yang dipakai transaksi tidak bisa dihapus (ada pesan alasan)
9. Pesan saat daftar kosong: semua halaman daftar (`EmptyState`)
10. Struktur folder: `models`, `database`, `services`, `pages` (+ `widgets`, `utils`)
11. Git: tiap anggota commit modulnya sendiri
