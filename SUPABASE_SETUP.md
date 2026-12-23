# Koneksi Dzikir Harian ke Supabase

Aplikasi ini sudah diintegrasikan dengan **Supabase Auth** (login/daftar pakai email + password)
dan **sinkronisasi data** ke tabel `user_data`. Data yang disinkronkan: progres harian, streak,
favorit, target harian, target per dzikir, dzikir kustom, achievement/badge, total dzikir, dan
pengaturan (mode gelap, ukuran font Arab, getar).

## Langkah setup

### 1. Buat project Supabase
1. Buka https://supabase.com dan login (bisa pakai GitHub).
2. Klik **New project**, isi nama (mis. `dzikir-harian`), database password, pilih region **Southeast Asia (Singapore)**.
3. Tunggu project selesai dibuat (±1-2 menit).

### 2. Jalankan SQL schema
1. Di dashboard project, buka **SQL Editor** → **New query**.
2. Copy seluruh isi file `supabase/schema.sql` di folder project ini, tempel, klik **Run**.
3. Pastikan muncul "Success". Tabel `public.user_data` sudah punya RLS sehingga tiap user
   hanya bisa membaca/menulis barisnya sendiri.

### 3. Atur autentikasi email
1. Buka **Authentication** → **Sign In / Providers** → pastikan **Email** aktif.
2. Untuk mempermudah development: klik provider **Email**, matikan **Confirm email**, lalu **Save**.
   Dengan ini daftar akun langsung masuk tanpa verifikasi email.
3. Kalau **Confirm email** dibiarkan aktif, setelah daftar user harus klik link di email dulu
   sebelum bisa login. Untuk web, isi **Authentication → URL Configuration → Site URL** dengan
   alamat web app kamu (mis. `http://localhost:8080`).

### 4. Isi kredensial di `.env`
1. Buka **Project Settings** (ikon gear) → **API** (atau **Data API**).
2. Copy **Project URL** dan **anon public key**. Jangan pakai `service_role` key.
3. Edit file `.env` di root project:

```env
SUPABASE_URL=https://xxxxxxxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6...
```

File `.env` sudah masuk `.gitignore`, jadi tidak akan ikut ter-commit ke GitHub.
Contoh isinya ada di `.env.example`.

### 5. Jalankan aplikasi
```bash
flutter pub get
flutter run -d chrome     # web
flutter run               # Android
```

Saat pertama daftar, aplikasi otomatis membuat baris di `user_data` untuk user tersebut.
Setiap perubahan data (tap dzikir, ubah target, favorit, dll) dikirim otomatis ke Supabase
setelah jeda ±0,7 detik. Tombol **Pengaturan → Sinkronkan ke cloud** bisa dipakai untuk kirim manual.

## Cara kerja singkat
- `lib/config/supabase_config.dart` — baca `.env`.
- `lib/main.dart` — inisialisasi Supabase.
- `lib/services/auth_service.dart` — login, daftar, logout via Supabase Auth.
- `lib/services/sync_service.dart` — tarik/dorong data ke tabel `user_data` (cache lokal tetap di SharedPreferences).
- `lib/services/local_storage.dart` — `hapusDataUser()` membersihkan data lokal saat logout/ganti akun.
- `supabase/schema.sql` — tabel + RLS.

## Catatan
- Saat logout, data lokal di perangkat dihapus supaya akun lain yang login di perangkat yang sama
  tidak melihat data sebelumnya. Data tetap aman di cloud dan akan diambil lagi saat login.
- Notifikasi pengingat tetap disimpan lokal per perangkat (tidak disinkronkan).
- Kalau `.env` belum diisi, aplikasi menampilkan layar petunjuk konfigurasi.
