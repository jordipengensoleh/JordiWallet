# JordiWallet (Dompet Jordi)

Aplikasi pengatur keuangan pribadi berbasis web (single-file HTML) yang juga dikemas menjadi aplikasi Android ringan berbasis WebView. Dirancang untuk mengelola saldo multi-dompet Indonesia secara **offline-first** menggunakan penyimpanan lokal perangkat (`localStorage`).

## Fitur Utama

- **Katalog 90 Bank & E-Wallet Indonesia + Dompet Custom**
  - **E-Wallet:** ShopeePay, GoPay, OVO, DANA, LinkAja, i.saku, AstraPay, Sakuku BCA, DOKU, MotionPay, KasPro, JakOne Pay, Flip, OCTO Pay, PayTren, Virgo.
  - **Bank Digital:** SeaBank, Bank Jago, blu by BCA Digital, Neo Bank (BNC), Allo Bank, Superbank, Krom Bank, LINE Bank, Jenius, hibank, Bank Raya.
  - **Bank Umum & Syariah:** BCA, BRI, BNI, Mandiri, BSI, BTN, CIMB Niaga, Danamon, Permata, OCBC, Panin, Maybank, Mega, Sinarmas, KB Bank, UOB, SMBC/BTPN, Muamalat, BCA Syariah, dll.
  - **Bank Daerah (BPD):** Bank BJB, Bank DKI, Bank Jateng, Bank Jatim, BPD DIY, BPD Bali, dan BPD seluruh Indonesia.
  - Dukungan tambah **Dompet Custom** di luar katalog.
- **4 Dompet Favorit di Beranda:** Pin hingga 4 bank atau e-wallet utama agar beranda tetap rapi; dompet aktif lainnya otomatis masuk ke laci lipat *Dompet Lainnya*.
- **Proteksi Tabungan & "Tabungan Saat Ini Terpakai":** Target tabungan bulanan di dompet pilihan, peringatan jika pengeluaran menyentuh tabungan, serta fitur mengurangi/menghapus tabungan dengan label **Tabungan Saat Ini Terpakai** lengkap dengan riwayat & tombol *Undo*.
- **Daftar Cicilan & PayLater:** Catat cicilan bertenor atau rutin, jatuh tempo, progres pembayaran, estimasi bulan lunas, rasio cicilan terhadap pemasukan, serta bayar 1 klik yang otomatis terhubung ke riwayat transaksi.
- **Daftar Keinginan (Wishlist):** Pantau target barang berdasarkan dana siap pakai.
- **Pencatatan Lengkap & Analitik:** Pemasukan (termasuk fitur *Bagi Gaji* otomatis), Pengeluaran, Tambah Saldo, Transfer antar dompet, Filter lanjutan, Ekspor `.CSV`, serta Backup/Restore JSON.
- **Mode Terang & Gelap:** Tampilan segar *Botanical Emerald* (Terang) dan *Deep Pine* (Gelap).
- **Asisten Keuangan AI (Opsional):** Hubungkan **Gemini API Key** pribadi milikmu sendiri langsung dari menu Pengaturan.

## Privasi Data

- Semua saldo, transaksi, tabungan, cicilan, dan API key disimpan **lokal di perangkat** (`localStorage`).
- Tidak ada server eksternal yang mengumpulkan data keuanganmu.

## Cara Menjalankan

### 1. Di Browser (Web / Desktop / HP)
Cukup buka file `my_local_wallet.html` langsung di browser modern (Chrome, Edge, Safari, Firefox).

### 2. Build APK Android (Windows)
Proyek ini menggunakan build pipeline ringan tanpa Gradle:

1. Siapkan folder `build-tools/` berisi:
   - `aapt2.exe`
   - `android.jar`
   - `dx.jar`
   - `uber-apk-signer.jar`
2. Pastikan JDK terpasang (sesuaikan path `JAVA_HOME` di `build_apk.bat` bila perlu).
3. Jalankan:
   ```bat
   build_apk.bat
   ```
4. Hasil APK bertanda tangan debug akan tersedia di `MyLocalWallet.apk`.

## Struktur Proyek

```text
.
├── my_local_wallet.html          # Kode utama aplikasi (HTML, CSS, JS)
├── android-src/                  # Wrapper Android WebView
│   ├── AndroidManifest.xml
│   ├── assets/my_local_wallet.html
│   ├── res/                      # Ikon & string resource
│   └── src/com/localwallet/app/  # MainActivity.java & R.java
├── build_apk.bat                 # Skrip build APK Windows
├── generate_icons.ps1            # Generator ikon launcher
├── LICENSE                       # Lisensi MIT
└── README.md
```

## Lisensi

Proyek ini dirilis sebagai perangkat lunak sumber terbuka di bawah lisensi [MIT](LICENSE).
