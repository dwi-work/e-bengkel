# Backup dan Pemulihan

Dokumen ini adalah spesifikasi Tahap 0. Prosedur operasional lengkap diuji pada
Tahap 16 sebelum rilis MVP.

## Keputusan MVP

- Backup database dijadwalkan mingguan.
- Retensi minimum adalah 12 minggu.
- Owner adalah peran operasional yang memiliki akses backup.
- Storage backup harus berada di lokasi/akun yang terkontrol dan tidak dapat
  diakses oleh browser aplikasi.
- Export atau file backup tidak boleh dimasukkan ke repository.
- Backup tidak boleh memuat service-role key, password database, atau secret
  aplikasi.

## Lingkup Backup

Backup database Supabase meliputi:

- Data pelanggan dan kendaraan.
- Booking, service job, pekerjaan tambahan, dan audit.
- Invoice, pembayaran, stok, dan inventory movement.
- Pengaturan bengkel dan konfigurasi data.

Backup Supabase Storage meliputi:

- Foto kendaraan.
- Foto sebelum/dalam/sesudah pengerjaan.
- Bukti transfer/QRIS.
- Metadata path yang tersimpan di database.

## Penyimpanan dan Akses

- Gunakan mekanisme backup resmi Supabase yang tersedia pada paket layanan.
- Retensi backup disesuaikan agar minimal tersedia 12 minggu.
- Jika memakai download/export tambahan, simpan dalam encrypted storage dengan
  akses terbatas pada Owner/administrator berwenang.
- Jangan membuat bucket publik untuk backup atau menyimpan backup di folder
  frontend.
- Catat setiap tindakan backup dan pemulihan melalui audit log yang dapat
  ditelusuri.

## Prosedur Backup

1. Jalankan backup database mingguan pada jadwal operasional yang disepakati.
2. Verifikasi bahwa backup dibuat dan memuat timestamp/pengidentifikasi yang sah.
3. Pastikan scope database dan Storage tercatat dalam metadata backup.
4. Simpan metadata pada tabel `backups` atau referensi penyimpanan yang aman.
5. Hapus backup lama hanya setelah melewati retensi 12 minggu.
6. Jika backup gagal, tampilkan status gagal kepada Owner dan catat kegagalan
   tanpa menyimpan konten/secret.

## Prosedur Pemulihan Non-Produksi

1. Pilih database Supabase demo/test yang terpisah dari produksi.
2. Pilih backup terakhir yang telah terverifikasi.
3. Pulihkan database pada lingkungan non-produksi.
4. Pulihkan file Storage pada bucket test yang terpisah.
5. Jalankan migrasi hanya jika dokumentasi pemulihan menyatakan perlunya.
6. Jalankan seed/test untuk memastikan aplikasi dapat membaca data yang dipulihkan.
7. Verifikasi setidaknya:
   - User dan role uji.
   - Booking, service job, dan status.
   - Invoice dan pembayaran.
   - Stok dan inventory movement.
   - Foto/bukti privat masih dapat diakses role yang benar.
8. Catat hasil pemulihan, waktu, versi backup, dan masalah yang ditemukan.

Pemulihan dianggap berhasil hanya jika data dan relasi dapat diverifikasi, bukan
sekadar karena proses ekspor atau restore menghasilkan status sukses.

## Larangan dan Perlindungan

- Tidak boleh menjalankan seed/reset demo pada database produksi.
- Tidak boleh menjalankan restore produksi dari browser aplikasi.
- Tidak boleh memberikan service-role key kepada frontend atau pengguna biasa.
- Tidak boleh menghapus bukti, invoice, payment, atau movement hanya untuk
  membersihkan data hasil pemulihan.
