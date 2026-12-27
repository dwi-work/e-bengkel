# Keamanan dan Row Level Security

Dokumen ini memetakan hak akses MVP untuk Owner, Admin, Teknisi, dan Customer.
Keamanan data tetap ditegakkan oleh RLS dan PostgreSQL RPC; navigasi frontend
hanya menyembunyikan fungsi yang tidak relevan.

## Matriks Akses

`C` = lihat, `U` = ubah, `N` = buat, `R` = rollback/void terkontrol.

| Data/Fungsi | Owner | Admin | Teknisi | Customer |
|---|---|---|---|---|
| Profil sendiri | C/U | C/U | C/U | C/U |
| Profil pengguna lain | C; kelola role | C terbatas untuk operasi | Tidak | Tidak |
| Kendaraan sendiri | C | C/U milik customer | C pada pekerjaan ditugaskan | C/U/N miliknya |
| Kendaraan customer lain | C | C/U sesuai kebutuhan operasional | Tidak, kecuali pekerjaan ditugaskan | Tidak |
| Booking sendiri | C | C/U/N untuk operasional | C pada pekerjaan terkait | C/N/U pembatalan miliknya |
| Konfirmasi/penjadwalan ulang booking | C sesuai kebijakan | C/U/N | Tidak | Tidak |
| Service job | C | C/U/N | C/U pada job ditugaskan | C pada kendaraannya, tanpa data internal teknisi |
| Checklist, catatan, hasil teknisi | C | C | C/U pada job ditugaskan | C untuk catatan/file yang dipublikasikan |
| Pekerjaan tambahan | C | C/N; darurat dapat menyetujui atas nama Customer | C/N pada job ditugaskan | C/U hanya permintaan kendaraannya |
| Layanan dan harga | C/U/N | C/U/N sesuai hak Admin | C read | C read pada pemesanan |
| Inventaris | C/U/N | C/U/N sesuai hak operasional | C terbatas pada kebutuhan job | Tidak |
| Invoice | C | C/U/N | C read pada job ditugaskan, tidak ubah invoice | C miliknya |
| Diskon | C tanpa batas, wajib alasan | C/U maks. 10%, wajib alasan | Tidak | Tidak |
| Pembayaran tunai | C read/R | C/N verified | Tidak | Tidak |
| Bukti transfer/QRIS | C | C/U verifikasi/reject | Tidak | C/N/U bukti miliknya |
| Laporan | C | C untuk operasional terbatas | Tidak | Tidak |
| Pengaturan bengkel | C/U | C/U terbatas operasional | Tidak | Tidak |
| Audit log | C | C operasional sesuai kebutuhan | Tidak | Tidak |
| Role assignment | C; role change tercatat | Tidak | Tidak | Tidak |
| Backup/restore | C; akses dibatasi | Tidak | Tidak | Tidak |

## Prinsip RLS

Setiap tabel yang dapat diakses melalui Supabase client harus memiliki RLS aktif.
Policy harus memenuhi semua kondisi berikut:

- Identitas berasal dari `auth.uid()`, bukan nominal/role yang dikirim browser.
- Role sumber kebenaran berasal dari tabel role/profil yang dilindungi dan dapat
  dibaca secara aman.
- Customer dibatasi pada foreign key kepemilikan kendaraan/job/invoice.
- Teknisi dibatasi pada `technician_id` atau relasi service job yang ditugaskan.
- Admin dibatasi pada fungsi operasional yang ada pada matriks.
- Owner mendapat akses laporan/pengaturan secara eksplisit, bukan policy umum
  yang memberi akses ke semua data.

Pada schema awal Tahap 2, RLS sudah aktif tetapi belum ada policy untuk tabel
`profiles`, `customers`, `vehicles`, `services`, `workshop_settings`,
`operating_hours`, dan `workshop_holidays`. Akses API karena itu tertutup
secara default sampai policy per peran dibuat dan diuji pada Tahap 3.

Pembuatan atau perubahan role tidak boleh dilakukan oleh user dari client.
Perubahan role hanya diterima oleh Owner melalui RPC terkontrol atau tindakan
administrator database yang membentuk audit log.

## Storage

Bucket untuk dokumen pribadi dan file pengerjaan bersifat privat.

| Bucket/Kategori | Unggah | Lihat | Hapus |
|---|---|---|---|
| Foto kendaraan | Customer pemilik/Admin | Pemilik/Admin/Owner/Teknisi pada job terkait | Admin/Owner terkontrol |
| Foto sebelum/sesudah pengerjaan | Teknisi ditugaskan/Admin | Admin/Owner/Teknisi pada job/Customer pemilik untuk file dipublikasikan | Admin/Owner; tidak fisik pada audit |
| Bukti transfer/QRIS | Customer pemilik/Admin | Customer pemilik/Admin/Owner | Tidak boleh fisik; void/reject |

Storage policy wajib memvalidasi:

- Jalur file memakai UUID, bukan nama file dari pengguna.
- MIME type dan extension berada dalam allowlist.
- Ukuran file tidak melebihi batas yang ditetapkan sebelum upload.
- Pengguna memiliki relasi bisnis yang sah ke kendaraan/job/invoice.
- Akses menggunakan signed URL atau policy privat; bucket tidak boleh publik.

Metadata dan path file disimpan dalam tabel database. Kegagalan upload tidak
boleh menghasilkan record status selesai atau bukti terverifikasi seolah berhasil.

## Skenario Pengujian RLS

Setiap skenario dijalankan sebagai pengguna yang benar-benar memakai sesi
Supabase Auth.

### Customer

- Customer dapat membaca dan mengubah profil/kendaraan miliknya.
- Customer tidak dapat membaca profil atau kendaraan Customer lain.
- Customer tidak dapat membuat booking untuk kendaraan milik Customer lain.
- Customer hanya dapat menyetujui pekerjaan tambahan milik kendaraannya.
- Customer tidak dapat membaca foto internal atau bukti milik Customer lain.
- Customer tidak dapat mengubah role atau memberikan diskon.

### Teknisi

- Teknisi hanya dapat membaca pekerjaan yang ditugaskan kepadanya.
- Teknisi tidak dapat membaca pekerjaan Teknisi lain.
- Teknisi tidak dapat menyetujui pekerjaan tambahan atas nama Customer.
- Teknisi tidak dapat mengubah invoice, payment, atau stok secara langsung.
- Teknisi hanya dapat mengubah transisi status yang diizinkan.

### Admin

- Admin dapat mengelola booking, penerimaan kendaraan, dan penugasan.
- Admin dapat memberi diskon maks. 10%; diskon >10% ditolak oleh database.
- Admin dapat memverifikasi transfer/QRIS atau menolaknya dengan alasan.
- Admin dapat menyetujui pekerjaan tambahan kategori darurat atas nama Customer.
- Admin tidak dapat mengubah role Owner/Admin/Teknisi.

### Owner

- Owner dapat membaca laporan, audit, pengaturan, dan backup.
- Owner dapat mengelola akun Admin dan Teknisi.
- Owner dapat memberikan diskon di atas batas Admin.
- Owner tidak perlu memiliki akses service-role key di browser.

## Pengujian Wajib

- Pelanggan tidak dapat membaca atau mengubah kendaraan customer lain.
- Teknisi tidak dapat membaca atau mengubah job lain.
- Customer tidak dapat melakukan update role.
- Admin tidak dapat memberi diskon di atas 10%.
- Owner dapat memberikan diskon sesuai kewenangan.
- Payment transfer/QRIS tidak menjadi paid sebelum verifikasi.
- Customer/Admin/Teknisi tidak dapat mengunggah atau membaca file privat di luar
  relasi bisnisnya.
- RPC booking serentak tidak melampaui kapasitas slot.
