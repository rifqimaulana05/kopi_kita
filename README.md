# Kopi Kita – Aplikasi Coffee Shop (Flutter + sqflite)

Aplikasi manajemen coffee shop: kelola kategori & menu, catat transaksi, dan lihat ringkasan penjualan.
Data tersimpan di database lokal sqlite (3 tabel: `categories` -> `menus` -> `transactions`, dengan foreign key).

## Cara menjalankan
Flutter stable terbaru. Folder `android/` belum ada, jadi buat dulu kerangkanya:

```bash
flutter create kopi_kita --platforms=android
# salin isi zip ini ke dalam folder kopi_kita/ (timpa pubspec.yaml dan lib/)
cd kopi_kita
flutter pub get
flutter analyze
flutter run        # emulator Android atau HP
```

## Pembagian modul
| Anggota | Modul | File |
|---|---|---|
| **Rifqi** | Fondasi app + Kategori (CRUD) | `lib/main.dart`, `lib/pages/home_page.dart`, `lib/database/database_helper.dart`, `lib/database/category_dao.dart`, `lib/models/category.dart`, `lib/utils/*`, `lib/pages/category_page.dart`, `lib/pages/category_form_page.dart`, `pubspec.yaml` |
| **Dhiemaz** | Menu (CRUD, pencarian, filter kategori) | `lib/database/menu_dao.dart`, `lib/models/menu_item.dart`, `lib/pages/menu_page.dart`, `lib/pages/menu_form_page.dart` |
| **Dhyo** | Transaksi + Dashboard | `lib/database/transaction_dao.dart`, `lib/database/dashboard_dao.dart`, `lib/models/transaction_item.dart`, `lib/pages/transaction_page.dart`, `lib/pages/transaction_form_page.dart`, `lib/pages/dashboard_page.dart` |

Urutan kerja yang disarankan: Rifqi commit fondasi dulu (supaya app bisa jalan), lalu Dhiemaz dan Dhyo menyusul.

### Contoh commit per anggota
```bash
# Rifqi
git add pubspec.yaml lib/main.dart lib/pages/home_page.dart lib/database/database_helper.dart lib/utils
git commit -m "feat(core): setup app, bottom navigation, dan database sqlite"
git add lib/models/category.dart lib/database/category_dao.dart lib/pages/category_page.dart lib/pages/category_form_page.dart
git commit -m "feat(kategori): CRUD kategori dengan pencarian dan validasi hapus"

# Dhiemaz
git add lib/models/menu_item.dart lib/database/menu_dao.dart lib/pages/menu_page.dart lib/pages/menu_form_page.dart
git commit -m "feat(menu): CRUD menu, pencarian, dan filter kategori"

# Dhyo
git add lib/models/transaction_item.dart lib/database/transaction_dao.dart lib/pages/transaction_page.dart lib/pages/transaction_form_page.dart
git commit -m "feat(transaksi): pesanan baru dan riwayat transaksi"
git add lib/database/dashboard_dao.dart lib/pages/dashboard_page.dart
git commit -m "feat(dashboard): ringkasan jumlah data dan total penjualan"
```

## Pemetaan ke syarat tugas
1. Flutter + Dart, jalan di emulator Android: ✔
2. Minimal 6 halaman + `NavigationBar`: 7 halaman (Dashboard, Menu, Form Menu, Kategori, Form Kategori, Transaksi, Form Transaksi)
3. Dashboard berisi jumlah data dan total nilai: `dashboard_page.dart`
4. sqlite 3 tabel + foreign key: `database_helper.dart`
5. CRUD data master: Kategori dan Menu (Transaksi: tambah, lihat, hapus)
6. `Form` + `TextFormField` + `validator` (wajib isi, angka valid): ketiga form
7. Pencarian/filter: Kategori, Menu (+ filter kategori), Transaksi
8. Dialog konfirmasi hapus; data yang dipakai transaksi tidak bisa dihapus, dengan pesan alasan: `lib/utils/dialogs.dart` + `_delete` di tiap halaman
9. Pesan saat daftar kosong: semua halaman daftar
10. Struktur folder `models`, `database`, `pages`: ✔
11. Git: tiap anggota commit modulnya sendiri (lihat contoh di atas)
