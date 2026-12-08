# Pharmora — Manajemen Persediaan Obat

Aplikasi Flutter Web-first untuk pengelolaan inventori farmasi, pengadaan,
obat keluar FEFO, dan ringkasan keuangan.

## Menjalankan

```powershell
flutter pub get
flutter run -d chrome
```

Build:

```powershell
flutter build web
```

## Persistensi

Data disimpan melalui `shared_preferences` pada browser lokal. Browser refresh
tidak menghapus data, tetapi data tidak sinkron lintas browser/perangkat dan
tidak menggantikan basis data REST. Lapisan `InventoryStore` dipisahkan sebagai
abstraksi lokal agar dapat diganti dengan implementasi REST.
Data lokal yang rusak atau tidak dapat diparse tidak ditimpa secara diam-diam;
aplikasi menampilkan pesan kegagalan dan memungkinkan pemuatan ulang.

## Asumsi bisnis

- Penjualan adalah satu-satunya transaksi pendapatan.
- Pemakaian internal dan tulis hapus tidak menghasilkan pendapatan.
- Semua pengeluaran memakai HPP rata-rata tertimbang yang dipertahankan untuk
  batch-batch isu berikutnya.
- Penerimaan pengadaan menghitung ulang HPP:
  `(nilai buku lama + jumlah diterima × harga beli) / stok baru`.
- Pengeluaran FEFO memilih batch dengan tanggal kedaluwarsa terdekat yang belum
  kedaluwarsa. Transaksi ditolak tanpa perubahan stok jika stok FEFO tidak cukup.
- Batch kedaluwarsa harus dicatat saat penerimaan atau saat membuat obat.

## Reset data

Data awal berlabel `DUMMY DATA`. Gunakan tombol reset restart pada Beranda untuk
mengembalikan seluruh data lokal ke seed awal.
