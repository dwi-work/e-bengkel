# Bengkel Management

Aplikasi web responsif untuk manajemen operasional bengkel mobil dan motor.

## Prasyarat

- Node.js LTS 24
- npm
- Supabase CLI dan Docker untuk menjalankan database lokal serta migration
- Project Supabase untuk integrasi database dan autentikasi

## Instalasi

1. Masuk ke direktori yang berisi `package.json`:

   ```bash
   cd /Users/user/Project/e-bengkel/e-bengkel
   pwd
   test -f package.json
   ```

   Jangan menjalankan `npm install` dari `/Users/user/Project/e-bengkel`
   karena direktori tersebut adalah folder induk dan tidak berisi
   `package.json`.

2. Aktifkan Node LTS 24:

   ```bash
   export NVM_DIR="$HOME/.nvm"
   [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
   nvm install 24
   nvm use 24
   node --version
   npm --version
   ```

   Setelah `nvm use 24`, `node --version` harus menampilkan `v24.x.x`.

3. Pasang dependency:

   ```bash
   npm install
   ```

4. Salin konfigurasi contoh:

   ```bash
   cp .env.example .env.local
   ```

5. Isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_PUBLISHABLE_KEY` pada
   `.env.local`. Jangan gunakan service-role key di frontend.

## Menjalankan aplikasi

```bash
npm run dev
```

## Database lokal

Di macOS, pasang Supabase CLI dengan `brew install supabase/tap/supabase`,
pasang dan jalankan Docker Desktop, lalu dari direktori project jalankan:

```bash
supabase start
supabase db reset
npm run db:test
```

`supabase db reset` hanya untuk database lokal: perintah ini mengulang migration
dan mengisi seed fiktif. Jangan menjalankannya pada project Supabase produksi.

## Quality gate

```bash
npm run typecheck
npm run lint
npm run test
npm run build
```