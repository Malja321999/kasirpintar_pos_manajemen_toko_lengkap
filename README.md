# KasirPintar POS - Manajemen Toko Lengkap

Aplikasi kasir (Point of Sale) berbahasa Indonesia untuk toko kecil: penjualan, stok, pembelian, arus kas, hutang piutang, dan laporan. Aplikasi utamanya ada di `index.html`, tanpa server, database, atau proses build.

## Fitur

### Penjualan
- **Kasir / Etalase**: cari nama atau barcode, filter kategori, keranjang belanja.
- **Pembayaran**: Tunai, Transfer / QRIS, dan Tempo (hutang dengan DP dan jatuh tempo). Tempo hanya untuk pelanggan terdaftar.
- **Diskon**: nominal, persen, atau promo dengan minimal belanja.
- **Struk**: bisa dicetak atau dikirim lewat WhatsApp.
- **Harga grosir dan member**: otomatis dipakai saat pelanggan berkategori Grosir atau Member dipilih di pembayaran.
- **Scan barcode** dengan kamera HP (perlu HTTPS dan browser yang mendukung, misalnya Chrome Android).
- **Riwayat Penjualan**: cari transaksi, cetak ulang struk, retur sebagian atau seluruhnya, dan batalkan transaksi.

### Produk dan stok
- Produk, harga beli, jual, grosir dan member, kategori, batas stok minimum.
- Pembelian per kemasan (kodi, dus) yang otomatis dihitung ke satuan eceran.
- Riwayat mutasi stok dan stok opname.
- Peringatan stok menipis di Dashboard.
- Pembelian / kulakan (tunai atau tempo) dan retur pembelian.

### Keuangan
- Arus kas masuk dan keluar serta saldo kas.
- Hutang pemasok dan piutang pelanggan, bisa dibayar bertahap, dengan riwayat pembayaran.
- Tutup kasir harian untuk mencocokkan uang di laci.

### Laporan
- Dashboard dengan grafik.
- Laporan harian, bulanan, tahunan, dan saldo.
- Estimasi laba bersih = laba kotor + pendapatan lain - biaya usaha.
- Ekspor CSV berisi rincian transaksi (tombol **Excel**).

### Data dan pengguna
- Pelanggan, pemasok, dan operator dengan hak akses.
- Pengaturan nama, alamat, dan telepon toko.
- Ganti password, simpan cadangan, dan pulihkan data.

## Cara menjalankan

**Di komputer:** unduh `index.html`, lalu buka dengan Chrome atau Edge.

**Lewat GitHub Pages** (bisa dibuka dari HP):
1. Di akun gratis, repo harus **Public**.
2. Buka **Settings → Pages**.
3. Pilih **Deploy from a branch**, branch `main`, folder `/ (root)`, lalu **Save**.
4. Buka `https://malja321999.github.io/kasirpintar_pos_manajemen_toko_lengkap/`.

## Pasang di HP dan pakai tanpa internet

Buka alamat GitHub Pages di Chrome, lalu pilih menu **⋮ → Tambahkan ke layar utama**. Setelah pernah dibuka sekali dengan internet, aplikasi tetap bisa dipakai saat offline. Kirim struk WhatsApp tetap memerlukan internet.

## Akun awal

| Username | Password | Hak akses bawaan |
|---|---|---|
| `admin` | `admin` | Semua menu |
| `kasir` | `kasir` | Penjualan, arus kas, hutang piutang, pelanggan dan pemasok |
| `gudang` | `gudang` | Produk, stok, pembelian, pelanggan dan pemasok |

Ganti semua password bawaan sebelum dipakai.

## Mencetak struk

1. Selesaikan transaksi, atau buka **Riwayat Penjualan → Struk**.
2. Ketuk **Cetak Struk**.
3. Pilih printer. Untuk printer thermal, atur ukuran kertas sesuai gulungan dan margin "None". Lebar struk dibatasi 80 mm.

Printer thermal Bluetooth di Android biasanya memerlukan aplikasi layanan cetak dari pabrikan atau aplikasi seperti RawBT.

## Pintasan keyboard

| Tombol | Fungsi |
|---|---|
| `F2` | Ke kolom pencarian kasir |
| `F8` | Lanjut bayar |
| `Esc` | Tutup jendela |

## Penyimpanan data

Data disimpan di `localStorage` browser:
- Tiap perangkat dan browser punya data sendiri, tidak tersinkron.
- Data hilang jika data browser dihapus.
- Simpan cadangan secara rutin lewat **Pengaturan → Simpan Cadangan**. Untuk pindah perangkat, pulihkan file tersebut di perangkat baru.

## Keterbatasan

- Login hanya pembatas sederhana di sisi browser, **bukan pengaman sungguhan**.
- Password tersimpan tanpa enkripsi, termasuk di file cadangan. Jangan unggah file cadangan ke repo ini.
- Tidak mendukung beberapa kasir dengan data bersama.
- Data awal hanyalah data contoh.

## Teknologi

HTML, CSS, dan JavaScript murni, ditambah [Chart.js](https://www.chartjs.org/) untuk grafik.
