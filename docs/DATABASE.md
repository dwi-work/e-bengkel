# Rancangan Database MVP

Dokumen ini menjadi spesifikasi operasional awal untuk `Tahap 0`.
Implementasi fisik database wajib dibuat sebagai migration SQL di
`supabase/migrations/` dan tidak boleh dipasang manual ke produksi.

## Prinsip

- Primary key menggunakan `uuid` atau tipe UUID yang konsisten.
- Semua foreign key harus memiliki tindakan pada delete yang aman.
- Nilai uang menggunakan `numeric`, bukan `float/double precision`.
- Timestamp menggunakan `timestamptz` dan semua nilai ditampilkan dalam zona
  waktu `Asia/Jakarta`.
- Nomor polisi dan nomor telepon dinormalisasi untuk pencarian sambil
  mempertahankan nilai tampilan asli.
- Transaksi penting tidak dihapus fisik; gunakan status `cancelled` atau
  `void`, alasan, dan audit log.
- Semua operasi lintas tabel yang berdampak pada stok, pembayaran, kapasitas,
  atau status wajib dijalankan sebagai PostgreSQL function/RPC atomik.

## Schema Awal (Tahap 2)

Migration awal membentuk tabel berikut:

| Tabel | Tujuan dan relasi |
|---|---|
| `profiles` | Satu-ke-satu dengan `auth.users`; berisi nama, nomor kontak, role, dan status akun |
| `customers` | Data customer dan walk-in; akun `profile_id` opsional dan unik, hanya boleh menaut ke profil ber-role customer |
| `vehicles` | Dimiliki satu customer; nomor polisi tampilan dan nilai normalisasi tersimpan |
| `services` | Katalog layanan dengan harga dan estimasi durasi |
| `workshop_settings` | Satu baris pengaturan bengkel; zona waktu `Asia/Jakarta`, IDR, durasi dan kapasitas slot, prefix invoice |
| `operating_hours` | Maksimal satu jadwal per hari dalam konvensi PostgreSQL DOW (Minggu=0, Sabtu=6) |
| `workshop_holidays` | Hari libur bengkel dan alasan |

Semua primary key menggunakan UUID kecuali kunci konfigurasi operasional yang
memang singleton/hari dalam minggu. Nilai harga memakai `numeric(14,2)`;
durasi, kapasitas, kilometer, tahun kendaraan, role, dan jam operasi memiliki
constraint domain. Waktu perubahan `updated_at` pada tabel terkait diperbarui
oleh trigger.

RLS diaktifkan pada semua tabel schema awal tanpa policy permisif. Sampai policy
per peran ditambahkan dan diuji pada Tahap 3, akses melalui Supabase client
ditolak secara default. Migration menautkan `profiles.id` ke `auth.users.id`;
seed tidak menyisipkan akun palsu langsung ke schema internal Supabase Auth.
Profil yang sudah tertaut ke customer tidak dapat dihapus atau berganti role
sampai relasinya dilepas melalui prosedur terkontrol.

`supabase/seed.sql` berisi layanan, pengaturan jam operasional, customer, dan
kendaraan fiktif untuk lokal/demo. Seed dijalankan oleh `supabase db reset` pada
database lokal, bukan oleh migration produksi. Jangan jalankan reset atau seed
pada database produksi.

## Entitas dan Relasi Utama

| Entitas | Pemilik data utama | Relasi penting |
|---|---|---|
| `profiles` | Pengguna autentikasi | `id` terhubung ke Supabase Auth user |
| `customers` | Customer | Satu profil customer opsional; customer walk-in tidak memerlukan akun |
| `vehicles` | Customer pemilik | Memiliki `customer_id` |
| `bookings` | Customer/Admin | Memiliki `customer_id`, `vehicle_id`, layanan, slot, dan status |
| `workshop_settings`, `operating_hours`, `workshop_holidays` | Bengkel/Owner | Profil lokasi, jam operasional, hari libur, kapasitas booking |
| `services` | Bengkel | Harga dan estimasi durasi |
| `service_jobs` | Bengkel/Teknisi | Memiliki booking atau walk-in, kendaraan, dan teknisi |
| `job_checklist_items` | Pekerjaan servis | Anak dari `service_jobs` |
| `job_notes` | Pekerjaan servis | Teknis, publikasi, waktu, dan aktor |
| `job_files` | Pekerjaan servis | Metadata dan path Supabase Storage |
| `additional_works` | Pekerjaan servis/Customer | Harga usulan, status persetujuan, alasan, dan aktor |
| `spare_parts` | Bengkel | Kode, nama, satuan, harga modal/jual, stok, stok minimum |
| `inventory_movements` | Bengkel | Jenis, jumlah, referensi pekerjaan, aktor, dan catatan |
| `invoices` | Pekerjaan servis | Nomor invoice, subtotal, diskon, total, dan status |
| `invoice_items` | Invoice | Layanan atau suku cadang beserta kuantitas dan harga |
| `payments` | Invoice | Nominal, metode, bukti, status verifikasi, dan aktor |
| `audit_logs` | Sistem | Entitas, ID entitas, aksi, perubahan, aktor, dan waktu |
| `backups` | Owner | Metadata file backup atau referensi provider, status, waktu |

## Constraint Minimum

- `profiles.role` terbatas: `owner`, `admin`, `technician`, `customer`.
- Satu profil hanya memiliki satu role aktif pada versi MVP.
- `vehicles.customer_id` wajib menunjuk customer yang valid.
- Booking harus memiliki customer, kendaraan milik customer itu, tanggal,
  slot waktu, dan paling sedikit satu layanan yang valid.
- Harga, diskon, pembayaran, stok, kuantitas, dan durasi tidak boleh negatif.
- Diskon invoice tidak boleh melebihi subtotal yang berlaku.
- Pembayaran tidak boleh memuat nominal lebih besar dari sisa tagihan
  kecuali transaksi digolongkan sebagai refund yang belum menjadi MVP.
- Stok aktual tidak boleh menjadi negatif.
- Nomor invoice dan nomor pembayaran bersifat unik.
- Pemakaian suku cadang hanya dapat merujuk pekerjaan atau transaksi sah.
- Audit log adalah append-only pada tingkat aplikasi dan database.
- Tidak boleh menghapus invoice, pembayaran, stok movement, persetujuan,
  atau pekerjaan tambahan yang perlu ditelusuri.

## Status dan Transisi

### Booking

Status:

1. `pending_confirmation`
2. `confirmed`
3. `rescheduled`
4. `cancelled`
5. `checked_in`

Transisi sah:

- `pending_confirmation -> confirmed`
- `pending_confirmation -> rescheduled -> pending_confirmation`
- `pending_confirmation -> cancelled`
- `confirmed -> rescheduled -> confirmed`
- `confirmed -> cancelled`
- `confirmed -> checked_in`
- `checked_in ->` hanya dilanjutkan menjadi `service_job`; status booking tidak
  kembali ke status operasional sebelumnya.

Customer dapat membuat dan membatalkan booking miliknya sebelum check-in sesuai
RLS dan RPC. Admin dapat mengonfirmasi, menjadwalkan ulang, dan membatalkan
booking. Pembatalan wajib memuat alasan dan mencatat audit.

### Service Job

Status:

1. `waiting_assignment`
2. `assigned`
3. `in_progress`
4. `waiting_additional_approval`
5. `completed`
6. `cancelled`

Transisi sah:

- `waiting_assignment -> assigned`
- `assigned -> in_progress`
- `in_progress -> waiting_additional_approval`
- `waiting_additional_approval -> in_progress`
- `in_progress -> completed`
- `assigned/in_progress/waiting_additional_approval -> cancelled`

Teknisi hanya dapat memperbarui pekerjaan yang ditugaskannya. Admin dapat
menugaskan atau membatalkan pekerjaan sebelum status selesai. Setelah
`completed`, perubahan status wajib melalui prosedur audit/void khusus dan
bukan tombol normal.

### Pekerjaan Tambahan

Status:

1. `proposed`
2. `pending_customer`
3. `approved`
4. `rejected`
5. `cancelled`

- Teknisi mengajukan `proposed`, lalu sistem memublikasikannya menjadi
  `pending_customer`.
- Customer pemilik kendaraan dapat `approve` atau `reject`.
- Admin dapat menyetujui sebagai darurat atas nama Customer. Prosedur ini
  membutuhkan kategori darurat, alasan, dan audit log.
- Admin tidak dapat menyetujui permintaan normal atas nama Customer.
- Permintaan yang ditolak atau dibatalkan dapat diganti dengan permintaan baru
  melalui record baru; record lama tidak diubah menjadi approved.
- Pekerjaan tambahan yang belum approved tidak boleh ditandai selesai.

### Invoice

Status:

1. `draft`
2. `issued`
3. `partially_paid`
4. `paid`
5. `void`

Transisi sah:

- `draft -> issued`
- `issued -> partially_paid`
- `issued -> paid`
- `partially_paid -> paid`
- `issued/partially_paid/paid -> void`

Invoice yang berisi pembayaran terverifikasi tidak dapat dihapus. Void wajib
memuat alasan, aktor, waktu, dan dampak pada audit/payment ledger. Nominal
diskon dicatat terpisah dari nominal pembayaran.

### Payment

Status:

1. `pending_verification` untuk transfer/QRIS
2. `verified`
3. `rejected`
4. `void`

Tunai dicatat langsung sebagai `verified`. Transfer dan QRIS dibuat sebagai
`pending_verification`, hanya dapat menjadi `verified` oleh Admin, dan dapat
menjadi `rejected` beserta alasan. Void juga wajib dicatat dan tidak menghapus
transaksi lama.

## Operasi Database Atomik yang Wajib Ada

Nama fungsi berikut adalah kontrak implementasi; penamaan fisik dapat disesuaikan
hanya jika migration menyimpannya secara eksplisit.

| Operasi | Efek atomik |
|---|---|
| `create_booking` | Validasi kepemilikan kendaraan, layanan, jam, hari libur, slot, dan insert booking |
| `confirm_booking` | Konfirmasi hanya oleh Admin dan pastikan kapasitas serta state valid |
| `reschedule_booking` | Ubah slot dengan validasi bentrok dan kapasitas; catat riwayat |
| `cancel_booking` | Ubah status, simpan alasan, dan lepaskan slot secara atomik |
| `check_in_vehicle` | Ciptakan penerimaan dan service job dari booking/walk-in |
| `transition_service_job` | Validasi role dan transisi status |
| `resolve_additional_work` | Customer/Admin darurat menyetujui atau menolak; catat audit |
| `record_cash_payment` | Buat payment verified, hitung saldo, dan perbarui status invoice |
| `verify_transfer_qris` | Verifikasi bukti transfer/QRIS dan perbarui saldo invoice |
| `reject_payment` | Tolak bukti dan catat alasan tanpa menghapus bukti |
| `record_inventory_movement` | Validasi stok, buat movement, dan ubah stok atomik |
| `void_invoice_or_payment` | Batalkan dengan alasan dan pembaruan audit atomik |

Setiap RPC melakukan validasi `auth.uid()`, role, kepemilikan relasi bisnis,
keadaan status saat ini, idempotency key yang relevan, dan `FOR UPDATE`/locking
untuk data yang dapat terkena permintaan serentak.

## Idempotency

- Booking dan pembayaran perlu kunci idempotency pada permintaan ulang.
- Setiap payment request menyimpan `idempotency_key` unik yang dipakai bersama
  invoice dan aktor.
- Booking reservation menyimpan reservation/slot key agar dua request bersamaan
  tidak dapat melampaui kapasitas.
- RPC yang gagal harus mengembalikan error yang aman untuk pengguna, sementara
  detail teknis tetap berada di log server/database yang terkontrol.

## Migration, Seed, dan Pengujian

- Migration awal: `supabase/migrations/20261227180000_initial_core_schema.sql`.
- Project Supabase lokal dikonfigurasi di `supabase/config.toml`.
- Apply seluruh migration dari database lokal kosong dan muat seed demo dengan
  `supabase db reset`.
- Uji schema dengan `npm run db:test` (`supabase test db`). Test pgTAP di
  `supabase/tests/database/initial_schema.test.sql` memeriksa tabel, foreign
  key, indeks nomor polisi, RLS, precision uang, dan penolakan input invalid.
- Seed hanya untuk development/demo dan tidak menjadi bagian migration. Jangan
  menjalankan `supabase db reset` terhadap project produksi.
- Tahap berikutnya menambahkan tabel booking, service job, persetujuan,
  inventaris, invoice, pembayaran, audit, dan backup melalui migration baru
  ketika prasyarat serta policy terkait siap.
