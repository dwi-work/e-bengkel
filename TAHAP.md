# Tahapan Pengembangan MVP

Dokumen ini memecah kebutuhan dalam [PRD.md](./PRD.md) menjadi tahapan
implementasi yang kecil dan dapat diverifikasi. Dokumen ini bukan perubahan
ruang lingkup atau pengganti PRD. Stack, aturan bisnis, peran, dan batas MVP
tetap mengikuti [AGENTS.md](./AGENTS.md) dan PRD.

## Cara menggunakan tahapan

- Selesaikan kriteria pada satu tahap sebelum menyatakan tahap itu selesai.
- Perubahan database dibuat melalui migration; jangan mengubah schema produksi
  secara manual.
- Setiap tahap harus menyertakan pengujian yang membuktikan kriteria tahap
  tersebut, bukan hanya tangkapan layar atau pemeriksaan manual.
- Jika implementasi menemukan aturan PRD yang belum cukup rinci, hentikan bagian
  terkait dan minta keputusan. Jangan mengisi kekosongan dengan aturan bisnis
  hasil asumsi.
- Urutan di bawah menunjukkan prasyarat kerja. Pekerjaan dengan prasyarat yang
  sama boleh diparalelkan setelah batas dan kontraknya disepakati.

## Tahap 0 — Mengunci spesifikasi operasional

**Tujuan:** menurunkan bagian PRD yang masih memerlukan keputusan menjadi
spesifikasi implementasi sebelum menyentuh fitur.

**Pekerjaan:**

- Petakan entitas, relasi, pemilik data, dan akses tiap peran ke rancangan
  database/RLS.
- Tetapkan diagram transisi status booking, servis, pekerjaan tambahan,
  invoice, pembayaran, serta pembatalan.
- Rinci aturan yang belum ditetapkan PRD, termasuk prosedur pekerjaan darurat,
  proses bootstrap Owner pertama, batas diskon dan kewenangan, serta prosedur
  backup dan pemulihan.

**Selesai jika:**

- [x] `docs/DATABASE.md` menjelaskan tabel, relasi, constraint, migration, dan
  operasi database atomik yang diperlukan.
- [x] `docs/SECURITY.md` memetakan izin Owner, Admin, Teknisi, dan Customer,
  termasuk akses Storage dan skenario uji RLS.
- [x] Keputusan yang memengaruhi scope, keamanan, transaksi, atau data telah
  disetujui dan dicatat; tidak ada aturan bisnis kritis yang masih berupa
  asumsi.

## Tahap 1 — Menyiapkan fondasi aplikasi

**Prasyarat:** Tahap 0.

**Pekerjaan:** siapkan React + Vite + TypeScript, npm, Tailwind CSS v4,
konfigurasi environment, font, dan script pengembangan sesuai stack yang
disetujui. Buat `.env.example` tanpa kredensial aktif.

**Selesai jika:**

- [x] `npm install` berhasil pada Node.js LTS.
- [x] `npm run dev` membuka aplikasi dasar tanpa error.
- [x] `npm run typecheck`, `npm run lint`, `npm run test`, dan `npm run build`
  tersedia dan berhasil pada fondasi awal.
- [x] Tidak ada secret aktif di source code, konfigurasi contoh, atau bundle
  frontend.

## Tahap 2 — Membuat schema dan data demo minimum

**Prasyarat:** Tahap 0 dan 1.

**Pekerjaan:** buat migration awal untuk profil/peran, pelanggan, kendaraan,
layanan, dan pengaturan bengkel yang diperlukan tahap-tahap berikutnya. Buat
seed fiktif untuk development/demo, terpisah dari produksi.

**Selesai jika:**

- [ ] Migration dapat diterapkan dari database kosong dan dapat diulang melalui
  alur migration project.
- [x] Foreign key, constraint, index, tipe uang, dan timestamp sesuai rancangan
  `docs/DATABASE.md`.
- [x] Seed mengisi data fiktif yang diperlukan untuk pengujian dan tidak berjalan
  otomatis pada produksi.
- [ ] Ada pengujian migration/schema yang membuktikan relasi dan constraint
  utama.

Catatan verifikasi: migration dan seed sudah diterapkan pada PostgreSQL lokal
terisolasi dan constraint utama diperiksa. Supabase CLI serta Docker tidak
tersedia di lingkungan ini, jadi `supabase db reset` dan pgTAP belum dijalankan;
dua kriteria tersebut tetap terbuka sampai diuji melalui workflow Supabase lokal.

## Tahap 3 — Mengimplementasikan autentikasi dan otorisasi

**Prasyarat:** Tahap 2.

**Pekerjaan:** integrasikan Supabase Auth untuk registrasi/login/logout/sesi,
prosedur aman pembuatan Owner pertama, perlindungan rute, RLS, dan policy awal
untuk data profil.

**Selesai jika:**

- [ ] Alur login, logout, dan pemulihan sesi berjalan menggunakan Supabase Auth.
- [ ] Akses langsung ke halaman terlindungi tanpa sesi ditolak dengan benar.
- [ ] Pengujian database/RLS menunjukkan batas akses sesuai peran untuk empat
  peran; Customer tidak dapat membaca profil Customer lain.
- [ ] Perubahan role tidak dapat dilakukan pengguna tanpa kewenangan dan
  perubahan yang diizinkan tercatat.

## Tahap 4 — Membuat kerangka navigasi dan pola UI

**Prasyarat:** Tahap 1 dan 3.

**Pekerjaan:** buat layout dan navigasi dasar yang berbeda sesuai peran, pola
form, status loading/error/empty/success, serta penanganan rute tidak dikenal.

**Selesai jika:**

- [ ] Setiap peran hanya melihat navigasi yang relevan; pengamanan data tetap
  ditegakkan oleh database, bukan navigasi saja.
- [ ] Layout dapat digunakan melalui browser pada lebar 360 px, 768 px, dan
  1280 px.
- [ ] Form contoh menunjukkan label, validasi, error, dan status proses dengan
  pola yang konsisten.
- [ ] Pemeriksaan aksesibilitas dasar mencakup navigasi keyboard dan fokus.

## Tahap 5 — Mengelola profil dan kendaraan Customer

**Prasyarat:** Tahap 3 dan 4.

**Pekerjaan:** implementasikan profil Customer serta tambah, lihat, ubah, dan
kelola beberapa kendaraan. Validasi input menggunakan Zod dan otorisasi/RLS.

**Selesai jika:**

- [ ] Customer dapat mengelola lebih dari satu kendaraan miliknya.
- [ ] Uji akses membuktikan Customer tidak dapat membaca atau mengubah kendaraan
  Customer lain, termasuk melalui permintaan langsung ke Supabase.
- [ ] Input tidak valid ditolak dengan pesan yang dapat dipahami.
- [ ] Daftar kendaraan memiliki loading, error, empty, dan success state serta
  dapat dipakai pada lebar 360 px.

## Tahap 6 — Menyediakan pengaturan jadwal dan booking atomik

**Prasyarat:** Tahap 2, 3, dan 5.

**Pekerjaan:** implementasikan pengaturan jam operasional, hari libur,
kapasitas slot, ketersediaan jadwal, pengajuan booking Customer, serta
konfirmasi, penjadwalan ulang, dan pembatalan oleh Admin. Operasi reservasi
kapasitas harus melalui fungsi database atomik.

**Selesai jika:**

- [ ] Sistem menolak jadwal di luar jam operasional, hari libur, dan slot penuh.
- [ ] Pengujian dua permintaan bersamaan membuktikan kapasitas tidak terlampaui.
- [ ] Uji hak akses membatasi Customer pada booking miliknya dan Admin pada
  fungsi yang diizinkan.
- [ ] Konfirmasi, perubahan jadwal, dan pembatalan menghasilkan status serta
  catatan yang konsisten dan dapat ditelusuri.

## Tahap 7 — Menangani booking Admin, walk-in, dan penerimaan kendaraan

**Prasyarat:** Tahap 6.

**Pekerjaan:** buat dashboard operasional awal, detail booking, pencatatan
Customer walk-in, penerimaan kendaraan, pembuatan pekerjaan servis, penugasan
Teknisi, dan papan servis.

**Selesai jika:**

- [ ] Admin dapat memproses booking terkonfirmasi dan membuat catatan walk-in.
- [ ] Pekerjaan servis terhubung ke kendaraan dan memiliki Teknisi yang
  ditugaskan.
- [ ] Papan servis menampilkan status terkini tanpa membuka data yang tidak
  diizinkan bagi peran terkait.
- [ ] Perubahan penting tercatat dan diuji pada skenario booking maupun
  walk-in.

## Tahap 8 — Mengimplementasikan alur kerja Teknisi

**Prasyarat:** Tahap 7.

**Pekerjaan:** buat dashboard tugas mobile-first, detail pekerjaan, transisi
status yang sah, checklist, catatan, kilometer, hasil akhir, dan rekomendasi
servis berikutnya.

**Selesai jika:**

- [ ] Teknisi hanya dapat membaca dan memperbarui pekerjaan yang ditugaskan
  kepadanya sesuai kewenangan.
- [ ] Transisi status yang tidak sah ditolak di database.
- [ ] Checklist dan hasil pengerjaan tersimpan serta dapat dilihat Admin.
- [ ] Alur utama dapat diselesaikan pada lebar 360 px dan memiliki state
  loading/error/empty/success yang sesuai.

## Tahap 9 — Menambahkan foto dan file privat

**Prasyarat:** Tahap 3, 5, dan 8.

**Pekerjaan:** integrasikan Supabase Storage untuk foto kendaraan dan foto
sebelum, selama, serta sesudah pengerjaan. Terapkan validasi file dan policy
berdasarkan peran/relasi bisnis.

**Selesai jika:**

- [ ] File dengan ukuran, MIME type, atau ekstensi yang tidak diizinkan ditolak.
- [ ] Nama/path file unik dan metadata/path terkait tercatat tanpa
  mempercayai nama dari pengguna.
- [ ] Pengujian membuktikan hanya pengguna yang berhak dapat mengakses file
  privat.
- [ ] Kegagalan upload ditampilkan dengan jelas dan tidak meninggalkan catatan
  pekerjaan yang seolah berhasil.

## Tahap 10 — Menangani pekerjaan tambahan dan persetujuan Customer

**Prasyarat:** Tahap 8 dan 9.

**Pekerjaan:** Teknisi mengajukan pekerjaan tambahan dengan alasan, rincian,
foto, dan harga usulan; Customer menyetujui/menolak; hasil persetujuan
terhubung ke pekerjaan dan audit.

**Selesai jika:**

- [ ] Teknisi tidak dapat menyetujui pekerjaan tambahan atas nama Customer.
- [ ] Customer hanya dapat memutuskan permintaan yang terkait dengan
  kendaraannya/pekerjaannya.
- [ ] Uji setuju, tolak, dan pengiriman ulang membuktikan status serta catatan
  persetujuan tetap konsisten.
- [ ] Pekerjaan tambahan yang belum disetujui tidak dapat ditandai sebagai
  pekerjaan yang telah dilakukan, kecuali prosedur darurat yang sudah
  ditetapkan pada Tahap 0.

## Tahap 11 — Mengelola invoice dan pembayaran

**Prasyarat:** Tahap 7, 8, dan 10.

**Pekerjaan:** buat invoice dari layanan dan pekerjaan yang sah, diskon dengan
alasan/aktor, pembayaran tunai, transfer, QRIS, bukti pembayaran, verifikasi
Admin, pembayaran sebagian/DP/pelunasan, dan pencetakan invoice/bukti.
Perubahan pembayaran dan status invoice harus atomik.

**Selesai jika:**

- [ ] Database menghitung atau memverifikasi subtotal, diskon, total,
  pembayaran tervalidasi, dan sisa tagihan.
- [ ] Pengujian mencakup tunai, transfer, QRIS, DP, pembayaran sebagian,
  pelunasan, bukti ditolak/perlu perbaikan, dan pengiriman ulang request.
- [ ] Transfer/QRIS tidak dihitung sebagai pembayaran tervalidasi sebelum
  verifikasi Admin; pembayaran tunai tidak meminta bukti upload Customer.
- [ ] Customer hanya dapat melihat invoice dan pembayaran miliknya; perubahan
  penting tercatat.
- [ ] Invoice dan bukti pembayaran dapat ditampilkan/dicetak dengan status yang
  sama dengan data tersimpan.

## Tahap 12 — Mengelola inventaris dan pemakaian suku cadang

**Prasyarat:** Tahap 2, 7, dan 11.

**Pekerjaan:** data suku cadang, stok awal, stok masuk/keluar, pemakaian pada
pekerjaan, riwayat pergerakan, peringatan stok minimum, dan pembaruan stok
atomik.

**Selesai jika:**

- [ ] Setiap perubahan stok menghasilkan pergerakan yang mencatat aktor, waktu,
  alasan, dan referensi yang relevan.
- [ ] Pengujian membuktikan pemakaian bersamaan/pengiriman ulang tidak
  menggandakan pengurangan stok.
- [ ] Stok negatif ditolak dan jumlah stok konsisten dengan riwayat pergerakan.
- [ ] Invoice pekerjaan menampilkan suku cadang yang benar tanpa menghitung
  pemakaian yang belum dikonfirmasi.

## Tahap 13 — Menyelesaikan portal Customer dan notifikasi aplikasi

**Prasyarat:** Tahap 6, 8, 10, dan 11.

**Pekerjaan:** tampilkan riwayat booking, status servis, catatan/foto yang
dibagikan, permintaan persetujuan, tagihan/pembayaran, buku servis, dan
notifikasi di dalam aplikasi. WhatsApp tetap berupa tautan/pesan manual sesuai
PRD.

**Selesai jika:**

- [ ] Customer dapat melihat alur booking sampai riwayat servis untuk
  kendaraannya sendiri.
- [ ] Data yang tidak dipublikasikan bengkel dan data Customer lain tidak
  ditampilkan maupun dapat diakses melalui API.
- [ ] Buku servis menampilkan tanggal, pekerjaan, kilometer, Teknisi, biaya,
  dan garansi yang tersedia.
- [ ] Notifikasi dalam aplikasi muncul untuk perubahan status yang disepakati;
  tidak ada klaim WhatsApp otomatis.

## Tahap 14 — Menyediakan pengelolaan Owner/Admin

**Prasyarat:** Tahap 3, 7, 11, dan 12.

**Pekerjaan:** kelola akun Admin/Teknisi, layanan dan harga, pengaturan
operasional, rekening/QRIS, identitas invoice, audit log, dan dashboard
operasional Owner/Admin sesuai izin PRD.

**Selesai jika:**

- [ ] Pengelolaan pengguna dan pengaturan dibatasi pada peran serta kewenangan
  yang disepakati.
- [ ] Perubahan role, diskon, pengaturan, dan transaksi penting memiliki
  riwayat aktor/waktu yang dapat ditelusuri.
- [ ] Owner dapat melihat ringkasan operasional yang berasal dari data nyata,
  bukan data hardcoded.
- [ ] Upload QRIS menggunakan aturan keamanan Storage dan dapat diganti tanpa
  membocorkan file privat.

## Tahap 15 — Membuat laporan dan ekspor

**Prasyarat:** Tahap 11, 12, dan 14.

**Pekerjaan:** laporan omzet, laba kotor, layanan terlaris, kinerja Teknisi,
dan metode pembayaran dengan filter periode serta ekspor CSV.

**Selesai jika:**

- [ ] Pengujian atas dataset terkontrol membuktikan hasil dan filter periode
  sesuai definisi laporan yang disetujui.
- [ ] Owner dapat mengunduh CSV yang dapat dibuka di Excel dan kolom/angka
  sesuai data yang ditampilkan.
- [ ] Peran selain yang berwenang tidak dapat membaca laporan.
- [ ] Tampilan menangani periode tanpa data dan kesalahan pemuatan.

## Tahap 16 — Menguji backup, pemulihan, dan data demo

**Prasyarat:** Tahap 2 dan 14.

**Pekerjaan:** dokumentasikan dan uji backup/pemulihan database serta file
Storage; lengkapi alur seed/reset khusus lingkungan demo.

**Selesai jika:**

- [ ] `docs/BACKUP.md` menjelaskan frekuensi, penyimpanan aman, akses, dan
  prosedur pemulihan yang sesuai layanan yang digunakan.
- [ ] Pemulihan diuji pada lingkungan non-produksi dan hasilnya diverifikasi
  terhadap data contoh, bukan hanya keberhasilan ekspor.
- [ ] Seed/reset demo tidak dapat dijalankan secara tidak sengaja terhadap
  produksi.
- [ ] Akses backup dibatasi dan tidak membocorkan kredensial atau data privat.

## Tahap 17 — Menyelesaikan dokumentasi, QA, dan kesiapan rilis

**Prasyarat:** seluruh tahap fitur yang masuk MVP.

**Pekerjaan:** lengkapi README dan dokumentasi deployment/keamanan/database/
backup; jalankan quality gate serta uji alur lintas peran dan ukuran layar.

**Selesai jika:**

- [ ] README menjelaskan Node.js LTS, clone, instalasi, Supabase, environment,
  migration/seed, menjalankan aplikasi, Owner pertama, test/build, dan
  deployment Vercel.
- [ ] `docs/DEPLOYMENT.md` menjelaskan environment Vercel/Supabase dan preview
  deployment tanpa mengklaim deployment berhasil sebelum diuji.
- [ ] Typecheck, lint, test relevan termasuk RLS, dan build berhasil.
- [ ] Alur lintas fitur diuji: booking kapasitas penuh/serentak, servis,
  persetujuan tambahan, pembayaran, stok, file privat, serta akses keempat
  peran.
- [ ] Layout diuji pada lebar 360 px, 768 px, dan 1280 px.
- [ ] Tidak ada secret aktif dalam repository atau bundle; dokumentasi dan hasil
  test menyebutkan batasan yang belum terselesaikan.

## Di luar rencana MVP

Jangan masukkan aplikasi native, WhatsApp Business API, payment gateway,
akuntansi lengkap, multi-cabang, loyalty, atau integrasi marketplace ke
tahapan di atas tanpa persetujuan perubahan kebutuhan sesuai PRD.
