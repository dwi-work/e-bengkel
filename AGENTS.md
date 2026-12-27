# AGENTS.md — Aturan Pengembangan Project

Dokumen ini berisi instruksi kerja untuk AI coding agent dan developer
yang mengerjakan project `bengkel-management`.

**Wajib dibaca sebelum melakukan perubahan:** `PRD.md`, `AGENTS.md`, dan
dokumentasi teknis terkait area yang dikerjakan.

Jika prompt pengguna bertentangan dengan dokumen ini, jangan diam-diam
mengubah arsitektur atau aturan bisnis. Jelaskan konflik dan minta
konfirmasi bila perubahan berdampak pada scope, keamanan, data, atau
teknologi.

## 1. Prinsip Kerja

- Bangun aplikasi sesuai PRD, bukan berdasarkan asumsi sendiri.
- Utamakan solusi sederhana, stabil, aman, dan mudah dirawat.
- Hindari overengineering, server terpisah, abstraksi yang tidak diperlukan,
  dan dependency berlebihan.
- Kode harus mudah dibaca developer pemula dan AI coding agent.
- Jangan membuat placeholder atau tombol palsu yang terlihat berfungsi.
- Jangan mengklaim fitur selesai sebelum implementasi dan pengujiannya
  benar-benar dilakukan.
- Pahami pola dan struktur yang sudah ada sebelum mengubah file.
- Jangan mengubah ruang lingkup, stack, role, atau aturan bisnis tanpa
  persetujuan pengguna.

## 2. Sumber Kebenaran

Urutan acuan project:

1. `PRD.md` — kebutuhan produk, pengguna, fitur, dan aturan bisnis.
2. `AGENTS.md` — standar pengembangan dan aturan kerja AI.
3. `docs/` — spesifikasi teknis rinci.
4. Migration dan schema database — struktur data aktual.
5. Source code — implementasi yang sedang berjalan.

Jika dokumentasi dan implementasi tidak konsisten, identifikasi
perbedaannya dan usulkan pembaruan. Jangan menebak.

## 3. Stack Wajib

Gunakan stack yang telah disetujui:

| Bagian | Teknologi |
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

**Jangan menambahkan Bun, Hono, Railway, server API terpisah, Next.js,
SQLite, atau database lain** tanpa persetujuan eksplisit. Keputusan ini
sengaja dibuat agar project lebih sederhana dan minim pengelolaan.

## 4. Arsitektur Aplikasi

- Aplikasi versi pertama adalah React + Vite yang di-host di Vercel.
- Supabase menyediakan PostgreSQL, Auth, Storage, dan Data API terkelola.
- Frontend menggunakan Supabase client untuk operasi data yang diizinkan.
- Tidak ada server API Hono/Railway pada versi pertama.
- Jangan memindahkan secret atau logika rahasia ke browser.
- Semua tabel yang diakses dari browser wajib memiliki RLS aktif dan
  policy yang diuji.
- Operasi bisnis penting dilakukan melalui PostgreSQL Functions/RPC
  yang memvalidasi hak akses dan menjalankan perubahan secara atomik.
- Supabase Edge Functions hanya boleh ditambahkan jika ada kebutuhan
  server-side yang jelas, misalnya integrasi pihak ketiga yang memakai
  secret. Jangan menambahkannya sekadar untuk membentuk lapisan backend.
- Jangan mengakses database dengan kredensial administrator dari browser.

## 5. Struktur dan Organisasi Kode

Gunakan struktur sederhana yang sesuai kebutuhan. Contoh:

```text
bengkel-management/
├── PRD.md
├── AGENTS.md
├── README.md
├── .env.example
├── package.json
├── package-lock.json
├── index.html
├── public/
├── src/
│   ├── app/
│   ├── components/
│   ├── features/
│   │   ├── bookings/
│   │   ├── customers/
│   │   ├── vehicles/
│   │   ├── service-jobs/
│   │   ├── invoices/
│   │   ├── payments/
│   │   ├── inventory/
│   │   └── reports/
│   ├── hooks/
│   ├── lib/
│   ├── routes/
│   └── styles/
├── supabase/
│   ├── migrations/
│   ├── seed.sql
│   └── config.toml
└── docs/
    ├── DATABASE.md
    ├── SECURITY.md
    ├── DEPLOYMENT.md
    └── BACKUP.md
```

Aturan struktur:

- Jangan membuat folder `apps/api` atau package backend jika tidak ada
  kebutuhan yang telah disetujui.
- Kelompokkan kode berdasarkan domain fitur.
- Pisahkan komponen UI, validasi, akses data, dan logika tampilan.
- Hindari satu file yang terlalu besar dan menangani banyak tanggung jawab.
- Jangan membuat lapisan abstraksi atau package bersama sebelum benar-benar
  diperlukan.

## 6. Aturan Frontend dan UI/UX

- Gunakan React function components dan TypeScript.
- Gunakan Tailwind CSS v4 dan komponen shadcn/ui + Radix UI.
- Gunakan lucide-react untuk ikon dan Plus Jakarta Sans sebagai font utama.
- Buat komponen reusable jika pola yang sama digunakan berulang.
- Setiap form harus memiliki label, validasi, pesan kesalahan, dan status
  proses yang jelas.
- Setiap halaman harus menangani loading, error, empty, dan success state.
- Jangan memakai data hardcoded sebagai pengganti data Supabase pada fitur
  yang sudah terhubung.
- Format mata uang menggunakan Rupiah (IDR).
- Tanggal dan waktu ditampilkan dengan zona waktu `Asia/Jakarta`.
- Status booking, servis, invoice, dan pembayaran harus konsisten.
- Perhatikan aksesibilitas, fokus keyboard, kontras, dan ukuran area sentuh.

### Responsivitas

- Customer dan teknisi: mobile-first, mulai dari lebar 360 px.
- Admin dan owner: nyaman digunakan di desktop dan tetap berfungsi di HP.
- Navigasi layar kecil harus mudah digunakan.
- Tabel panjang harus memiliki horizontal scroll atau tampilan kartu.
- Modal, dropdown, dan form tidak boleh terpotong.
- Uji setidaknya pada lebar 360 px, 768 px, dan 1280 px.

## 7. Aturan Akses Data Supabase

- Gunakan satu konfigurasi Supabase client yang terpusat.
- Gunakan hanya Supabase publishable/anon key yang memang aman untuk
  digunakan di browser.
- **Dilarang keras** memasukkan service-role key, password database,
  access token rahasia, atau secret pihak ketiga ke frontend.
- Jangan menganggap menyembunyikan tombol/menu sebagai keamanan.
- Semua tabel yang dapat diakses melalui Supabase client harus memiliki
  RLS aktif.
- Buat policy RLS berdasarkan identitas pengguna, role, kepemilikan data,
  dan relasi bisnis.
- Uji akses sebagai Owner, Admin, Teknisi, dan Customer.
- Customer tidak boleh membaca data customer lain.
- Teknisi hanya boleh membaca pekerjaan yang ditugaskan kepadanya dan
  data yang dibutuhkan untuk menyelesaikannya.
- Admin dan Owner hanya memperoleh kewenangan sesuai PRD.
- Jangan membuat policy luas seperti akses semua pengguna tanpa alasan
  dan persetujuan yang jelas.
- Gunakan pagination, filter, dan sorting untuk daftar yang dapat tumbuh.
- Hindari mengambil seluruh tabel jika hanya sebagian data yang diperlukan.

## 8. Validasi dan Logika Bisnis

- Gunakan Zod untuk validasi input di frontend.
- Validasi frontend meningkatkan pengalaman pengguna, tetapi bukan
  pengganti validasi keamanan di database.
- Aturan yang berdampak pada uang, stok, kepemilikan, role, dan kapasitas
  harus ditegakkan di database.
- Gunakan PostgreSQL constraint, foreign key, unique constraint, check
  constraint, index, RLS, dan PostgreSQL Functions sesuai kebutuhan.
- Jangan mempercayai nominal, role, status pembayaran, atau identitas
  pelaku yang dikirim browser tanpa pemeriksaan.
- Perhitungan total invoice, diskon, pembayaran, dan sisa tagihan harus
  dilakukan atau diverifikasi di database.
- Semua operasi penting harus memiliki penanganan error yang aman dan
  mudah dipahami pengguna.

## 9. Database, Migration, dan Integritas Transaksi

- Gunakan Supabase PostgreSQL sebagai database utama.
- Semua perubahan struktur database wajib dibuat sebagai migration SQL
  di `supabase/migrations/`.
- Jangan mengubah schema produksi secara manual tanpa migration yang
  dapat direproduksi.
- Gunakan primary key, foreign key, unique constraint, check constraint,
  dan index sesuai kebutuhan.
- Gunakan tipe numerik yang tepat untuk uang; jangan gunakan floating
  point untuk nilai uang.
- Simpan timestamp secara konsisten dan tampilkan dengan `Asia/Jakarta`.
- Jangan menghapus catatan transaksi atau audit yang dibutuhkan.
- Gunakan status void/cancelled beserta alasan untuk pembatalan transaksi.
- Seed data hanya untuk development/demo, bukan otomatis pada produksi.

Operasi berikut harus atomik dan tahan terhadap permintaan bersamaan
atau pengiriman ulang:

- Membuat dan mengonfirmasi booking terhadap kapasitas slot.
- Mencatat pembayaran dan memperbarui status invoice.
- Mengonfirmasi pemakaian suku cadang dan mengurangi stok.
- Membatalkan pekerjaan/transaksi yang berdampak pada stok dan tagihan.
- Mencatat persetujuan pekerjaan tambahan.

Gunakan PostgreSQL Functions/RPC, constraint, transaksi, dan locking
yang sesuai. Jangan memecah satu transaksi bisnis penting menjadi
beberapa update browser yang dapat meninggalkan data setengah jadi.

## 10. Authentication, Authorization, dan Keamanan

- Gunakan Supabase Auth untuk registrasi, login, logout, dan sesi.
- Jangan membuat sistem password sendiri atau menyimpan password di
  tabel aplikasi.
- Aktifkan dan uji RLS pada seluruh tabel yang terekspos melalui API.
- Pastikan policy memeriksa identitas pengguna dan kewenangannya.
- Perubahan role hanya boleh dilakukan oleh pihak berwenang dan harus
  tercatat.
- Simpan konfigurasi lokal di environment variables.
- Sediakan `.env.example` tanpa kredensial aktif.
- Jangan mencatat token, cookie, password, atau secret ke log.
- Gunakan HTTPS untuk seluruh deployment publik.
- Terapkan pembatasan percobaan login dan perlindungan abuse yang
  disediakan layanan, serta tambahkan kontrol bila diperlukan.
- Jangan mengirim detail internal database atau stack trace kepada user.

## 11. File Upload dan Storage

- Simpan foto kendaraan, foto pengerjaan, bukti pembayaran, dan QRIS
  di Supabase Storage.
- Gunakan bucket privat untuk file pribadi atau sensitif.
- Terapkan Storage policies yang memeriksa role dan kepemilikan data.
- Validasi ukuran, MIME type, dan ekstensi file.
- Gunakan nama file unik; jangan mengandalkan nama file dari pengguna.
- Database menyimpan path dan metadata file yang diperlukan.
- Tangani kegagalan upload tanpa membuat transaksi setengah jadi.
- Jangan membuat bucket publik untuk dokumen privat.

## 12. Data Contoh dan Mode Demo

- Sediakan seed data fiktif untuk development dan demonstrasi.
- Seed dapat mencakup owner, admin, teknisi, customer, kendaraan,
  layanan, booking, pekerjaan servis, suku cadang, invoice, dan pembayaran.
- Kredensial demo hanya untuk lingkungan demo dan harus dijelaskan di README.
- Jangan membuat akun demo atau memasukkan seed otomatis ke produksi.
- Sediakan cara menghapus dan mengisi ulang data demo tanpa menghapus
  data produksi.

## 13. Testing dan Quality Gate

Minimal lakukan:

- Typecheck TypeScript.
- Lint.
- Unit test untuk logika penting.
- Test RLS untuk keempat role.
- Test customer tidak dapat membaca data customer lain.
- Test teknisi tidak dapat membaca pekerjaan teknisi lain.
- Test booking saat kapasitas penuh dan saat dua permintaan bersamaan.
- Test persetujuan/penolakan pekerjaan tambahan.
- Test pembayaran tunai, transfer, QRIS, DP, pembayaran sebagian,
  pelunasan, dan pengiriman ulang request.
- Test pengurangan stok dan pencegahan stok negatif.
- Test upload dan akses file berdasarkan role.
- Build frontend.
- Test PostgreSQL Functions/RPC dan migration pada database pengujian.

Jangan menyatakan fitur selesai jika test yang relevan belum dijalankan
atau masih gagal tanpa penjelasan.

## 14. Perintah Project dan Developer Experience

Gunakan Node.js LTS dan npm agar setup mengikuti dokumentasi umum
React/Vite dan mudah dibantu ketika terjadi masalah.

Sediakan script root `package.json` minimal:

- `npm install` — memasang dependency.
- `npm run dev` — menjalankan aplikasi lokal.
- `npm run build` — membangun aplikasi.
- `npm run lint` — menjalankan lint.
- `npm run typecheck` — memeriksa TypeScript.
- `npm run test` — menjalankan test.

README harus menjelaskan langkah demi langkah:

1. Memasang Node.js LTS.
2. Mengunduh atau clone project.
3. Menjalankan `npm install`.
4. Membuat project Supabase.
5. Mengisi environment variables lokal.
6. Menjalankan migration dan seed development.
7. Menjalankan `npm run dev`.
8. Membuat akun Owner pertama dengan prosedur aman.
9. Menjalankan test dan build.
10. Menghubungkan repository GitHub ke Vercel untuk deployment.

Jangan menjanjikan aplikasi dapat berjalan tanpa konfigurasi Supabase.
Jangan meminta pengguna awam mengelola VPS atau server sendiri.

## 15. Deployment, Backup, dan Dokumentasi

### Deployment

- Frontend React + Vite di-deploy ke Vercel melalui integrasi GitHub.
- Supabase digunakan untuk database, Auth, dan Storage.
- Atur environment variables di Vercel dan lingkungan lokal.
- Jangan menambahkan Railway atau hosting backend lain pada versi pertama.
- Uji deployment preview sebelum mempromosikan perubahan ke produksi.
- Pisahkan project Supabase demo/development dan produksi bila diperlukan.

### Backup

- Dokumentasikan cara backup database dan file Storage.
- Tentukan frekuensi backup sesuai paket layanan dan kebutuhan operasional.
- Batasi akses ke file backup.
- Uji prosedur restore; backup tidak dianggap berhasil hanya karena
  proses export menghasilkan file.

### Dokumentasi wajib

- `README.md`: prasyarat, instalasi, konfigurasi, menjalankan aplikasi,
  akun demo, troubleshooting.
- `PRD.md`: kebutuhan produk dan aturan bisnis.
- `AGENTS.md`: standar kerja AI/developer.
- `docs/DATABASE.md`: tabel, relasi, constraint, index, migration,
  dan PostgreSQL Functions.
- `docs/SECURITY.md`: role, RLS, Storage, dan secret.
- `docs/DEPLOYMENT.md`: deployment Vercel, konfigurasi Supabase,
  environment variables, dan domain.
- `docs/BACKUP.md`: backup dan pemulihan database serta file.

## 16. Kriteria Selesai Setiap Pekerjaan

- [ ] Implementasi sesuai PRD dan permintaan yang disetujui.
- [ ] Tidak merusak fitur yang sudah ada.
- [ ] Validasi input dan aturan database tersedia.
- [ ] RLS dan otorisasi diuji untuk role terkait.
- [ ] Loading, error, empty, dan success state ditangani.
- [ ] Tampilan responsif dan diuji.
- [ ] Typecheck dan lint berhasil.
- [ ] Test yang relevan berhasil.
- [ ] Build berhasil.
- [ ] Migration dan seed diperbarui bila diperlukan.
- [ ] Dokumentasi diperbarui bila konfigurasi berubah.
- [ ] Tidak ada secret atau data pribadi yang bocor.
- [ ] Ringkasan perubahan, file yang diubah, hasil test, dan pekerjaan
  yang belum selesai dilaporkan.

## 17. Format Kerja AI untuk Setiap Tugas

Sebelum mengerjakan:

1. Baca `PRD.md` dan `AGENTS.md`.
2. Periksa struktur project dan implementasi terkait.
3. Identifikasi fitur, role, data, policy RLS, dan aturan bisnis yang
   terdampak.
4. Sampaikan rencana singkat untuk perubahan besar.
5. Jangan mengubah scope tanpa persetujuan.

Saat mengerjakan:

1. Kerjakan dalam perubahan kecil dan terarah.
2. Ikuti pola kode yang sudah ada.
3. Validasi input dan otorisasi di lapisan yang benar.
4. Tambahkan atau perbarui test.
5. Perbarui migration dan dokumentasi jika diperlukan.

Setelah mengerjakan:

1. Jalankan pemeriksaan yang relevan.
2. Laporkan hasil sebenarnya, termasuk kegagalan.
3. Sebutkan file utama yang berubah.
4. Sebutkan konfigurasi atau migration yang perlu dijalankan pengguna.
5. Jangan menyatakan deployment, backup, atau integrasi berhasil jika
   belum benar-benar diverifikasi.

---

**Aturan utama:** kualitas, keamanan, integritas transaksi, dan
kesesuaian dengan PRD lebih penting daripada jumlah kode atau kecepatan
menghasilkan implementasi.
