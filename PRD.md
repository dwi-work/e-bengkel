# PRD --- Sistem Manajemen Bengkel Mobil & Motor

**Versi:** 1.1\
**Tanggal:** 27 Desember 2026\
**Status:** Disetujui; stack disederhanakan sesuai keputusan 27 Desember 2026\
**Platform:** Web application responsif\
**Nama project:** `bengkel-management`

> Dokumen ini merupakan sumber utama kebutuhan produk. Setiap pekerjaan
> pengembangan wajib membaca `PRD.md` dan mengikuti aturan teknis dalam
> `AGENTS.md`.

## 1. Ringkasan

Sistem Manajemen Bengkel Mobil & Motor adalah aplikasi web untuk
mengelola operasional satu lokasi bengkel dalam satu sistem
terintegrasi.

Aplikasi mencakup proses dari pendaftaran pelanggan, pengelolaan
kendaraan, booking, penerimaan kendaraan, pengerjaan teknisi,
persetujuan pekerjaan tambahan, invoice, pembayaran, inventaris suku
cadang, hingga laporan bisnis.

Aplikasi bukan aplikasi mobile native. Customer dan teknisi menggunakan
browser HP, sedangkan admin dan owner dapat menggunakan browser laptop
maupun HP.

**Tujuan utama:** menggantikan proses administrasi yang tersebar atau
manual dengan alur digital yang mudah digunakan, tercatat, aman, dan
dapat dipantau.

## 2. Prinsip Produk

-   Satu usaha dan satu lokasi bengkel untuk versi pertama.
-   Satu sumber data utama menggunakan Supabase PostgreSQL.
-   Aplikasi berbasis web responsif, bukan aplikasi Android/iOS native.
-   Customer dan teknisi menggunakan pendekatan mobile-first, mulai dari
    lebar layar 360 px.
-   Admin dan owner dioptimalkan untuk laptop, tetapi tetap nyaman
    dibuka melalui HP.
-   Antarmuka modern, konsisten, mudah dipahami, dan tidak berlebihan.
-   Setiap pengguna hanya memperoleh akses sesuai perannya.
-   Data transaksi, persetujuan, dan perubahan stok harus dapat
    ditelusuri.
-   Kode harus modular, mudah dibaca, dan mudah dirawat.
-   Data contoh tersedia untuk demo dan pengujian; data contoh tidak
    boleh tercampur dengan data produksi.
-   Seluruh konfigurasi rahasia disimpan melalui environment variables,
    bukan ditulis langsung di source code.
-   Setiap perubahan struktur database harus menggunakan migration yang
    tersimpan di repository.

## 3. Stack Teknologi

| Bagian | Pilihan |
|---|---|
| Bahasa | TypeScript |
| Frontend | React + Vite |
| Runtime pengembangan | Node.js LTS |
| Package manager | npm |
| Styling | Tailwind CSS v4 |
| Komponen UI | shadcn/ui + Radix UI |
| Ikon | lucide-react |
| Font | Plus Jakarta Sans |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth |
| File storage | Supabase Storage |
| Akses data | Supabase client + PostgreSQL |
| Validasi | Zod |
| Grafik | Recharts |
| Hosting frontend | Vercel |
| Version control | GitHub |

### Prinsip arsitektur sederhana

- Aplikasi menggunakan React + Vite sebagai web frontend.
- Vercel digunakan untuk hosting frontend dan deployment otomatis dari GitHub.
- Supabase menyediakan PostgreSQL, Authentication, Storage, dan Data API terkelola.
- Untuk versi pertama, tidak dibuat server API terpisah. Aplikasi React mengakses Supabase melalui Supabase client.
- Semua tabel yang dapat diakses aplikasi wajib dilindungi Row Level Security (RLS). RLS adalah lapisan keamanan utama untuk membatasi data berdasarkan pengguna dan peran.
- Validasi form dilakukan di frontend untuk kenyamanan pengguna, tetapi aturan penting tetap harus ditegakkan oleh database melalui constraint, policy, dan PostgreSQL Functions.
- Operasi yang harus konsisten—seperti konfirmasi booking, pencatatan pembayaran, persetujuan pekerjaan tambahan, dan pengurangan stok—harus dijalankan secara atomik melalui PostgreSQL Functions/RPC dan transaksi database.
- Jangan menaruh service-role key, password database, atau secret apa pun di frontend. Hanya publishable/anon key Supabase yang memang dirancang untuk digunakan di browser yang boleh dipakai, dan itu pun harus disertai RLS yang benar.
- Supabase Storage digunakan untuk foto kendaraan, foto pengerjaan, bukti pembayaran, dan aset terkait. Bucket privat dan Storage policies digunakan untuk file yang tidak boleh diakses publik.
- Supabase Edge Functions hanya boleh ditambahkan jika kelak ada kebutuhan server-side yang nyata, misalnya integrasi pihak ketiga yang membutuhkan secret. Jangan membuat backend terpisah atau menambah layanan hosting tanpa kebutuhan dan persetujuan.
- Seluruh waktu operasional menggunakan zona waktu `Asia/Jakarta`.
- Deployment frontend dilakukan ke Vercel; database, autentikasi, dan file dikelola melalui Supabase.

## 4. Peran dan Hak Akses

Aplikasi memiliki empat peran utama.

### 4.1 Owner

-   Melihat dashboard bisnis dan operasional.
-   Melihat laporan omzet, laba kotor, layanan terlaris, kinerja
    teknisi, dan metode pembayaran.
-   Mengunduh laporan dalam format yang dapat dibuka di Excel.
-   Mengelola akun admin dan teknisi.
-   Mengelola pengaturan bengkel.
-   Mengelola data layanan dan inventaris sesuai kewenangan.
-   Membuat dan mengunduh backup database.
-   Melihat audit log.

### 4.2 Admin / Kasir

-   Mengelola booking dan konfirmasi jadwal.
-   Mencatat pelanggan walk-in.
-   Mengelola data pelanggan dan kendaraan.
-   Menerima kendaraan dan menugaskan teknisi.
-   Memantau papan servis.
-   Mengelola layanan dan harga sesuai hak akses.
-   Membuat invoice dan memberikan diskon sesuai kewenangan.
-   Mencatat pembayaran tunai.
-   Memeriksa bukti transfer dan QRIS.
-   Mencetak invoice dan bukti pembayaran.
-   Mengelola stok masuk, stok keluar, dan pemakaian suku cadang sesuai
    hak akses.
-   Menghubungi customer melalui WhatsApp secara manual.

### 4.3 Teknisi / Mekanik

-   Melihat daftar pekerjaan yang ditugaskan kepadanya.
-   Melihat informasi kendaraan dan keluhan yang relevan.
-   Memulai dan memperbarui status pengerjaan.
-   Mengisi checklist pekerjaan.
-   Menambahkan catatan dan foto sebelum, selama, dan sesudah
    pengerjaan.
-   Mengajukan pekerjaan tambahan beserta alasan, foto, dan harga
    usulan.
-   Mencatat hasil pengerjaan, kilometer, dan rekomendasi servis
    berikutnya.
-   Tidak dapat menyetujui pekerjaan tambahan atas nama customer.
-   Tidak dapat mengubah invoice atau status pembayaran.

### 4.4 Customer

-   Mendaftar dan login.
-   Mengelola profil.
-   Menambahkan dan mengelola lebih dari satu kendaraan.
-   Membuat dan melihat booking.
-   Melihat status serta perkembangan pengerjaan kendaraannya.
-   Melihat catatan dan foto yang dibagikan bengkel.
-   Menyetujui atau menolak pekerjaan tambahan.
-   Melihat invoice dan status pembayaran.
-   Mengunggah bukti transfer atau QRIS.
-   Melihat buku servis setiap kendaraan.
-   Hanya dapat mengakses data miliknya sendiri.

## 5. Fitur dan Prioritas MVP

### 5.1 Customer

**Prioritas P1** - Registrasi dan login. - Profil pelanggan. -
Pengelolaan beberapa kendaraan. - Booking dengan memilih kendaraan,
layanan, tanggal, dan jam tersedia. - Informasi keluhan saat booking. -
Melihat status booking dan servis. - Melihat catatan serta foto
pengerjaan yang dipublikasikan bengkel. - Melihat permintaan pekerjaan
tambahan. - Menyetujui atau menolak pekerjaan tambahan. - Melihat
invoice, total tagihan, diskon, pembayaran, dan sisa tagihan. -
Mengunggah bukti pembayaran transfer atau QRIS. - Melihat buku servis
per kendaraan: tanggal, pekerjaan, kilometer, teknisi, biaya, dan
garansi.

### 5.2 Admin

**Prioritas P1** - Dashboard operasional. - Daftar booking masuk dan
detail booking. - Konfirmasi, penjadwalan ulang, atau pembatalan booking
sesuai aturan. - Pengaturan penugasan teknisi. - Pencatatan customer
walk-in. - Penerimaan kendaraan. - Papan servis yang menampilkan
posisi/status kendaraan. - Pengelolaan pelanggan dan kendaraan. -
Pengelolaan layanan, harga, dan estimasi durasi. - Pembuatan invoice. -
Pemberian diskon dengan pencatatan alasan dan pengguna yang melakukan. -
Pencatatan pembayaran tunai. - Pemeriksaan dan verifikasi bukti
transfer/QRIS. - Cetak invoice dan bukti pembayaran. - Pengelolaan
inventaris sesuai hak akses. - Tombol atau tautan WhatsApp untuk
mengirim pesan secara manual.

### 5.3 Teknisi

**Prioritas P1** - Dashboard tugas yang mobile-friendly. - Daftar
pekerjaan yang ditugaskan. - Detail kendaraan dan keluhan. - Perubahan
status pengerjaan. - Checklist pekerjaan. - Catatan teknisi. - Upload
foto sebelum, selama, dan sesudah servis. - Pengajuan pekerjaan tambahan
dengan deskripsi, alasan, foto, dan harga usulan. - Pencatatan hasil
akhir pengerjaan. - Pencatatan kilometer saat servis. - Rekomendasi
servis berikutnya.

### 5.4 Owner

**Prioritas P1** - Dashboard servis hari ini. - Ringkasan omzet dan laba
kotor. - Daftar booking dan pekerjaan yang perlu ditangani. - Laporan
omzet. - Laporan laba kotor. - Laporan layanan terlaris. - Laporan
kinerja teknisi. - Laporan metode pembayaran. - Filter laporan
berdasarkan periode. - Export laporan ke format CSV yang dapat dibuka di
Excel. - Pengelolaan akun admin dan teknisi. - Pengaturan operasional
bengkel. - Backup dan prosedur pemulihan database.

### 5.5 Inventaris Suku Cadang

**Prioritas P1** - Data suku cadang: nama, kode, satuan, harga modal,
harga jual, dan stok. - Pencatatan stok awal. - Pencatatan stok masuk
dan keluar. - Pencatatan pemakaian suku cadang pada pekerjaan servis. -
Pengurangan stok otomatis ketika pemakaian dikonfirmasi. - Riwayat
pergerakan stok. - Peringatan stok minimum. - Pencegahan stok menjadi
negatif, kecuali ada aturan khusus yang disetujui owner dan tercatat.

### 5.6 Notifikasi

**Prioritas P1** - Informasi status booking. - Informasi perubahan
status servis. - Permintaan persetujuan pekerjaan tambahan. - Informasi
invoice dan pembayaran. - Notifikasi di dalam aplikasi. - WhatsApp
dilakukan secara manual melalui tautan atau tombol yang menyiapkan
pesan.

### 5.7 Pengaturan Bengkel

**Prioritas P1** - Nama dan informasi bengkel. - Jam operasional. - Hari
libur. - Kapasitas kendaraan per slot waktu. - Pengaturan layanan dan
estimasi durasi. - Informasi rekening bank. - Upload gambar QRIS. -
Pengaturan identitas invoice.

### 5.8 Sistem Pembayaran

Metode pembayaran: 1. Tunai. 2. Transfer bank. 3. QRIS.

Kemampuan pembayaran: - Pembayaran penuh. - Uang muka (DP). - Pembayaran
sebagian. - Pelunasan sisa tagihan. - Lebih dari satu pembayaran untuk
satu invoice. - Riwayat pembayaran. - Bukti pembayaran untuk transfer
dan QRIS. - Verifikasi admin untuk pembayaran transfer dan QRIS. - Cetak
atau tampilkan bukti pembayaran.

Status pembayaran minimal: - Belum dibayar. - Menunggu verifikasi. -
Dibayar sebagian. - Lunas. - Ditolak/perlu perbaikan bukti. - Dibatalkan
atau dikembalikan jika proses refund memang diimplementasikan.

Pembayaran tunai dicatat oleh admin/kasir dan tidak membutuhkan upload
bukti dari customer.

## 6. Di Luar Versi Ini

Fitur berikut tidak termasuk MVP dan hanya boleh dikerjakan setelah ada
persetujuan perubahan kebutuhan:

-   Aplikasi native Android atau iOS.
-   WhatsApp Business API atau notifikasi WhatsApp otomatis.
-   Payment gateway dan konfirmasi pembayaran otomatis.
-   Akuntansi lengkap, jurnal, neraca, dan laporan pajak.
-   Manajemen multi-cabang.
-   Program loyalitas, poin, voucher, dan keanggotaan.
-   Integrasi dengan marketplace atau penyedia suku cadang eksternal.

## 7. Alur Pengguna

### 7.1 Booking Customer

1.  Customer mendaftar atau login.
2.  Customer memilih kendaraan yang sudah tersimpan atau menambahkan
    kendaraan.
3.  Customer memilih layanan.
4.  Sistem menampilkan tanggal dan slot waktu yang masih tersedia.
5.  Customer memilih jadwal dan mengisi keluhan.
6.  Customer mengirim booking.
7.  Sistem memvalidasi kapasitas dan mencegah bentrok jadwal.
8.  Admin memeriksa dan mengonfirmasi booking.
9.  Customer menerima informasi status booking.
10. Customer datang ke bengkel.

### 7.2 Penerimaan dan Pengerjaan Servis

1.  Admin menerima kendaraan atau membuat catatan walk-in.
2.  Admin memeriksa data kendaraan dan keluhan.
3.  Admin membuat pekerjaan servis dan menugaskan teknisi.
4.  Teknisi memulai pekerjaan.
5.  Teknisi mengisi checklist, catatan, dan foto.
6.  Jika ada pekerjaan tambahan, teknisi mengajukannya.
7.  Customer menerima rincian dan menyetujui atau menolak.
8.  Pekerjaan tambahan hanya boleh dilakukan setelah persetujuan,
    kecuali tindakan keselamatan darurat yang memiliki prosedur dan
    persetujuan khusus.
9.  Teknisi menyelesaikan pekerjaan dan mengisi hasil akhir.
10. Admin memeriksa penyelesaian pekerjaan.

### 7.3 Invoice dan Pembayaran

1.  Admin membuat invoice dari pekerjaan dan suku cadang yang digunakan.
2.  Sistem menghitung subtotal, diskon, total, pembayaran yang sudah
    diterima, dan sisa tagihan.
3.  Customer dapat membayar penuh atau sebagian.
4.  Pembayaran tunai dicatat kasir.
5.  Pembayaran transfer/QRIS diunggah customer atau dicatat sesuai
    prosedur bengkel.
6.  Admin memverifikasi bukti transfer/QRIS.
7.  Sistem memperbarui status pembayaran berdasarkan jumlah pembayaran
    yang tervalidasi.
8.  Invoice dan bukti pembayaran dapat dicetak.
9.  Riwayat servis tersimpan pada kendaraan.

### 7.4 Alur Owner

1.  Owner login.
2.  Owner melihat ringkasan aktivitas hari ini.
3.  Owner memantau booking, pekerjaan, dan pembayaran.
4.  Owner membuka laporan berdasarkan periode.
5.  Owner mengunduh laporan.
6.  Owner mengelola pengguna, pengaturan bengkel, dan backup sesuai
    kewenangan.

## 8. Halaman Aplikasi

### 8.1 Customer

-   Beranda.
-   Kendaraan Saya.
-   Tambah/Edit Kendaraan.
-   Booking Servis.
-   Riwayat Booking.
-   Status Servis.
-   Detail Pengerjaan.
-   Persetujuan Pekerjaan Tambahan.
-   Tagihan dan Pembayaran.
-   Buku Servis.
-   Profil.

### 8.2 Admin

-   Dashboard.
-   Booking.
-   Detail Booking.
-   Penerimaan Kendaraan.
-   Papan Servis.
-   Detail Pekerjaan.
-   Pelanggan.
-   Kendaraan.
-   Layanan.
-   Invoice.
-   Pembayaran.
-   Inventaris.
-   Riwayat Stok.
-   Pengaturan operasional sesuai hak akses.

### 8.3 Teknisi

-   Dashboard Tugas.
-   Daftar Pekerjaan.
-   Detail Servis.
-   Checklist Pekerjaan.
-   Catatan dan Foto.
-   Pengajuan Pekerjaan Tambahan.
-   Hasil Pengerjaan.
-   Rekomendasi Servis.

### 8.4 Owner

-   Dashboard Bisnis.
-   Laporan Omzet.
-   Laporan Laba Kotor.
-   Laporan Layanan.
-   Laporan Teknisi.
-   Laporan Pembayaran.
-   Layanan.
-   Inventaris.
-   Manajemen Pengguna.
-   Pengaturan Bengkel.
-   Audit Log.
-   Backup dan Pemulihan.

### 8.5 Arah Desain

-   Modern, profesional, sederhana, dan konsisten.
-   Customer dan teknisi menggunakan pendekatan mobile-first.
-   Admin dan owner menggunakan dashboard dengan sidebar pada layar
    besar.
-   Pada layar kecil, navigasi dashboard harus berubah menjadi pola yang
    nyaman untuk HP.
-   Tabel harus memiliki tampilan responsif, misalnya horizontal scroll
    atau tampilan kartu.
-   Form harus memiliki validasi dan pesan kesalahan yang jelas.
-   Status booking, servis, dan pembayaran harus mudah dibedakan.
-   Gunakan komponen UI yang konsisten dan dapat digunakan ulang.

## 9. Data yang Disimpan

Kelompok data utama:

1.  **Users dan Profiles:** identitas pengguna, email, nomor HP, role,
    dan status akun. Kredensial autentikasi dikelola Supabase Auth.
2.  **Customers:** profil dan informasi kontak pelanggan.
3.  **Vehicles:** pemilik, jenis kendaraan, merek, model, nomor polisi,
    tahun, kilometer, dan informasi relevan lainnya.
4.  **Bookings:** customer, kendaraan, layanan, tanggal, slot waktu,
    keluhan, dan status.
5.  **Service Jobs:** booking atau walk-in, kendaraan, teknisi, status,
    checklist, catatan, foto, kilometer, dan garansi.
6.  **Additional Works:** pekerjaan tambahan, alasan, foto, harga
    usulan, status persetujuan, waktu, dan pihak yang menyetujui.
7.  **Services:** nama layanan, deskripsi, harga, estimasi durasi, dan
    status aktif.
8.  **Spare Parts:** kode, nama, satuan, harga modal, harga jual, stok,
    dan batas stok minimum.
9.  **Inventory Movements:** jenis pergerakan, jumlah, referensi
    pekerjaan, pengguna, waktu, dan catatan.
10. **Invoices and Payments:** nomor invoice, rincian item, subtotal,
    diskon, total, pembayaran, metode, bukti, status, dan waktu.
11. **Settings and Reports:** jam operasional, hari libur, kapasitas
    booking, rekening, QRIS, serta data agregat laporan.
12. **Audit Logs and Backups:** aktivitas penting, perubahan data,
    aktor, waktu, dan metadata backup.

### Aturan data

-   Setiap tabel menggunakan primary key yang konsisten.
-   Relasi menggunakan foreign key.
-   Data penting memiliki `created_at` dan `updated_at`.
-   Data transaksi tidak boleh dihapus sembarangan; gunakan pembatalan
    atau status void dengan alasan dan audit log.
-   Harga dan nilai uang disimpan menggunakan tipe numerik yang tepat,
    bukan floating point.
-   Zona waktu aplikasi menggunakan `Asia/Jakarta`; waktu disimpan dan
    ditampilkan secara konsisten.
-   Nomor polisi dan nomor telepon perlu dinormalisasi untuk pencarian,
    tanpa menghilangkan nilai tampilan asli.
-   Foto dan dokumen disimpan di Supabase Storage; database menyimpan
    metadata dan path file.
-   Kebijakan retensi dan penghapusan data harus memperhatikan kebutuhan
    bisnis dan privasi.

## 10. Aturan Bisnis, Keamanan, dan Kriteria Selesai

### 10.1 Aturan Bisnis

1.  **Hak akses:** setiap pengguna hanya dapat mengakses fungsi dan data
    sesuai perannya.
2.  **Autentikasi:** autentikasi menggunakan Supabase Auth; password
    tidak disimpan dalam tabel aplikasi.
3.  **Booking:** sistem harus memvalidasi jam operasional, hari libur,
    kapasitas slot, dan bentrok jadwal.
4.  **Persetujuan pekerjaan tambahan:** pekerjaan tambahan harus
    disetujui customer sebelum dikerjakan dan persetujuannya tercatat.
5.  **Pembayaran:** DP, pembayaran sebagian, dan pelunasan harus
    tercatat sebagai transaksi terpisah yang terhubung ke invoice.
6.  **Verifikasi:** pembayaran transfer dan QRIS tidak dianggap lunas
    sebelum diverifikasi admin.
7.  **Tunai:** pembayaran tunai dicatat oleh kasir dengan nominal,
    waktu, dan pengguna pencatat.
8.  **Stok:** pemakaian suku cadang harus tercatat dan mengurangi stok
    secara konsisten.
9.  **Audit:** perubahan penting pada booking, pekerjaan, persetujuan,
    diskon, invoice, pembayaran, stok, dan pengguna harus tercatat.
10. **Backup:** backup harus dapat dibuat, disimpan secara aman, dan
    memiliki prosedur pemulihan yang diuji.
11. **Privasi:** customer hanya dapat melihat data miliknya sendiri.
12. **Teknisi:** teknisi hanya dapat mengakses pekerjaan yang ditugaskan
    kepadanya dan data yang diperlukan untuk pekerjaan tersebut.
13. **Owner:** owner memiliki akses laporan dan pengaturan sesuai
    kebijakan role.
14. **Data produksi:** data contoh tidak boleh dimasukkan otomatis ke
    database produksi.

### 10.2 Keamanan Teknis

-   Validasi input dilakukan di frontend untuk pengalaman pengguna dan
    ditegakkan kembali oleh database melalui constraint, RLS, serta
    PostgreSQL Functions untuk operasi penting.
-   Otorisasi ditegakkan pada database melalui RLS dan PostgreSQL
    Functions, bukan hanya dengan menyembunyikan menu di frontend.
-   Terapkan Row Level Security (RLS) pada tabel yang dapat diakses
    melalui Supabase client.
-   Jangan mengekspos service-role key, secret, atau kredensial database
    ke frontend. Publishable/anon key hanya boleh digunakan bersama RLS
    yang sudah diuji.
-   Batasi ukuran, tipe, dan akses file upload.
-   Gunakan signed URL atau kebijakan Storage yang sesuai untuk file
    privat.
-   Gunakan perlindungan/rate limiting yang tersedia pada layanan
    autentikasi dan tambahkan kontrol tambahan bila pengujian keamanan
    menunjukkan kebutuhan.
-   Hindari pencatatan password, token, atau data rahasia ke log.
-   Gunakan HTTPS pada deployment.
-   Perubahan pembayaran dan stok harus atomik dan tahan terhadap
    permintaan ganda melalui PostgreSQL Functions/RPC, constraint, dan
    transaksi database.
-   Terapkan validasi status/transisi agar pekerjaan atau invoice tidak
    melompat ke status yang tidak sah.

### 10.3 Kriteria Selesai MVP

-   [ ] Empat peran pengguna dapat login dan hanya mengakses fitur yang
    diizinkan.
-   [ ] Customer dapat mengelola beberapa kendaraan.
-   [ ] Customer dapat membuat booking dan sistem mencegah kapasitas
    terlampaui.
-   [ ] Admin dapat menangani booking dan walk-in.
-   [ ] Admin dapat menugaskan teknisi dan memantau papan servis.
-   [ ] Teknisi dapat mengelola pekerjaan, checklist, catatan, dan foto.
-   [ ] Persetujuan pekerjaan tambahan tersimpan dan dapat ditelusuri.
-   [ ] Invoice mendukung diskon, DP, pembayaran sebagian, dan
    pelunasan.
-   [ ] Tunai, transfer, dan QRIS dapat dicatat dengan status yang
    benar.
-   [ ] Bukti transfer/QRIS dapat diverifikasi admin.
-   [ ] Pemakaian suku cadang memperbarui stok secara konsisten.
-   [ ] Customer dapat melihat buku servis kendaraannya.
-   [ ] Owner dapat melihat dan mengunduh laporan.
-   [ ] Backup dan prosedur pemulihan telah diuji.
-   [ ] Tidak ada secret yang terekspos di frontend atau repository.
-   [ ] `npm install` berhasil pada lingkungan pengembangan yang didukung.
-   [ ] `npm run dev` menjalankan aplikasi sesuai petunjuk README.
-   [ ] Pemeriksaan TypeScript, lint, test, dan build berhasil.
-   [ ] Dokumentasi instalasi, konfigurasi, deployment, dan backup
    tersedia.

------------------------------------------------------------------------

**Ketentuan perubahan:** setiap perubahan terhadap ruang lingkup, fitur,
role, aturan bisnis, atau stack harus diperbarui di PRD dan disetujui
sebelum implementasi. Jika ada konflik antara prompt singkat dan PRD,
ikuti PRD dan minta klarifikasi untuk perubahan yang berdampak besar.
