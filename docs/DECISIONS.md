# Keputusan Operasional Tahap 0

Dokumen ini mencatat keputusan yang mengunci implementasi Tahap 0 ke tahap
selanjutnya. Keputusan yang bertentangan dengan dokumen ini tidak boleh
dimasukkan sebagai asumsi tanpa persetujuan perubahan scope.

| Area | Keputusan disetujui | Dampak implementasi |
|---|---|---|
| Pekerjaan darurat | Admin selalu dapat menyetujui pekerjaan tambahan darurat atas nama Customer | Tambahkan kategori darurat, alasan, aktor persetujuan, waktu, dan audit log; Admin tidak boleh menyetujui permintaan normal atas nama Customer |
| Bootstrap Owner pertama | Dibuat manual oleh administrator database Supabase | Buat Auth user, tetapkan role owner di tabel aman, pastikan hanya satu Owner awal yang dibuat; tidak ada endpoint publik untuk pembuatan Owner |
| Batas diskon | Admin maksimal 10%; Owner tidak dibatasi MVP | Diskon Admin >10% ditolak oleh database; diskon dan actor dicatat; keputusan batas Owner di masa depan dapat ditambahkan sebagai policy terpisah |
| Backup | Mingguan, retensi 12 minggu | Backup dijadwalkan mingguan; retensi minimum 12 minggu; detail pemulihan diuji pada Tahap 16 |

## Keputusan Bootstrap Owner

Prosedur:

1. Administrator yang berwenang membuat user melalui Supabase Auth.
2. Administrator memastikan user memiliki email yang dapat dikontrol Owner.
3. Administrator menambahkan/mengubah profil role menjadi `owner` melalui
   operasi SQL administrator atau RPC khusus yang membentuk audit log.
4. Sistem tidak menyediakan registrasi publik untuk role Owner.
5. Perubahan role berikutnya hanya dapat dilakukan oleh Owner melalui fungsi
   terkontrol atau administrator database sesuai prosedur Tahap 3.
6. Jangan menyimpan service-role key atau password database di repository,
   environment frontend, atau log.

## Keputusan Pekerjaan Darurat

Pekerjaan darurat dapat disetujui oleh Admin atas nama Customer. Implementasi
harus mencatat bahwa persetujuan adalah override darurat, menyimpan alasan
darurat, waktu, Admin yang menyetujui, dan referensi Customer/pekerjaan.
Permintaan darurat tetap terpisah dari persetujuan normal dan tidak mengubah
hak Customer untuk menyetujui atau menolak permintaan normal.

## Keputusan Diskon

- Admin dapat memberi diskon sampai 10% dari subtotal invoice.
- Diskon persis 10% diperbolehkan.
- Admin tidak dapat memberi diskon di atas 10%.
- Owner dapat memberi atau mengubah diskon melalui kewenangan Owner.
- Setiap diskon menyimpan nominal/persentase yang dipakai, alasan, actor,
  dan waktu.
- Perhitungan final invoice dilakukan atau diverifikasi database.

## Keputusan Backup

Backup dijadwalkan **mingguan** dengan **retensi 12 minggu** untuk implementasi
MVP. Frekuensi harian atau PITR dapat dipertimbangkan setelah kebutuhan operasional
dan paket Supabase dikunci pada Tahap 16.
