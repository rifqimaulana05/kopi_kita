# Tambahan Fitur: Pemesanan Kopi Online (Pick Up) + Status + Poin Member

## Alur
1. Pelanggan pilih menu -> keranjang -> **Lanjut ke Pemesanan**.
2. Isi form: pilih member (atau tamu), nama pengambil, **jam pengambilan**, catatan -> **Pesan untuk Diambil**.
3. Pesanan masuk dengan status **Menunggu**. Barista mengubah status di halaman detail pesanan:
   `Menunggu -> Diproses -> Siap Diambil -> Selesai` (bisa **Dibatalkan** selama Menunggu/Diproses).
4. Saat pesanan **Selesai** dan pemesan adalah member, poin otomatis bertambah (Rp 1.000 = 1 poin, hanya sekali).
   Kalau pesanan selesai dihapus, poinnya ditarik kembali.
5. Total penjualan di dashboard hanya menghitung pesanan **Selesai**.

## Perubahan database (versi 3, dibuat ulang otomatis)
- Tabel baru `members` (id, name, phone, points).
- Tabel `transactions` bertambah: `member_id` (FK ke members), `pickup_time`, `notes`, `status`, `points_earned`.
- Total sekarang 5 tabel: categories, menus, members, transactions, transaction_items.

## Pembagian & daftar file

### Rifqi - Member + database + profil
| | File |
|---|---|
| baru | `lib/models/member.dart`, `lib/database/member_dao.dart`, `lib/pages/member_page.dart`, `lib/pages/member_form_page.dart` |
| diubah | `lib/database/database_helper.dart`, `lib/pages/profile_page.dart`, `lib/utils/dialogs.dart` |

```bash
git checkout -b fitur/member
git add lib/database/database_helper.dart lib/utils/dialogs.dart
git commit -m "feat(db): skema v3 dengan tabel members dan kolom pesanan pick up"
git add lib/models/member.dart lib/database/member_dao.dart lib/pages/member_page.dart lib/pages/member_form_page.dart
git commit -m "feat(member): CRUD member dengan pencarian dan validasi nomor HP"
git add lib/pages/profile_page.dart
git commit -m "feat(profil): ringkasan poin member dan menu kelola member"
git push -u origin fitur/member
```

### Dhiemaz - Pemesanan pick up
| | File |
|---|---|
| baru | `lib/models/order_status.dart`, `lib/pages/checkout_page.dart` |

```bash
git checkout -b fitur/pickup-order
git add lib/models/order_status.dart
git commit -m "feat(pesanan): aturan status pesanan dan perhitungan poin"
git add lib/pages/checkout_page.dart
git commit -m "feat(pesanan): form pemesanan pick up (member, jam ambil, catatan)"
git push -u origin fitur/pickup-order
```

### Dhyo - Status pesanan + dashboard
| | File |
|---|---|
| baru | `lib/widgets/status_badge.dart` |
| diubah | `lib/models/transaction_record.dart`, `lib/database/transaction_dao.dart`, `lib/database/dashboard_dao.dart`, `lib/pages/cart_page.dart`, `lib/pages/transaction_page.dart`, `lib/pages/transaction_detail_page.dart`, `lib/pages/dashboard_page.dart` |

```bash
git checkout -b fitur/status-pesanan
git add lib/models/transaction_record.dart lib/database/transaction_dao.dart lib/widgets/status_badge.dart
git commit -m "feat(status): data pesanan pick up, ubah status, dan poin member"
git add lib/pages/cart_page.dart
git commit -m "feat(keranjang): lanjut ke halaman pemesanan"
git add lib/pages/transaction_page.dart lib/pages/transaction_detail_page.dart
git commit -m "feat(pesanan): filter status, stepper status, batalkan pesanan"
git add lib/database/dashboard_dao.dart lib/pages/dashboard_page.dart
git commit -m "feat(dashboard): pesanan aktif, member, poin, penjualan dari pesanan selesai"
git push -u origin fitur/status-pesanan
```

Urutan merge: Rifqi -> Dhiemaz -> Dhyo. App baru bisa dikompilasi setelah ketiganya ter-merge
(model `transaction_record` yang berubah dipakai semua halaman).
Setelah merge, jalankan `flutter pub get`, `flutter analyze`, `flutter run`.

## Checklist uji manual (untuk presentasi)
1. Profil > Kelola Member: tambah member (coba kosong, huruf, kurang dari 10 digit, nomor kembar), ubah, hapus.
2. Menu > tekan + beberapa menu > ikon keranjang > Lanjut ke Pemesanan.
3. Pilih member, kosongkan jam ambil lalu tekan Pesan (harus muncul error), pilih "30 menit lagi", pesan.
4. Tab Pesanan: filter status, cari nama. Buka pesanan, ubah status sampai Selesai.
5. Profil > Kelola Member: poin member bertambah. Dashboard: total penjualan ikut naik.
6. Coba hapus member yang punya pesanan (harus ditolak dengan pesan alasan).
7. Tutup app penuh lalu buka lagi: data harus masih ada.
