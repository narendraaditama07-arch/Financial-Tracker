# Financial Tracker – Panduan untuk Non-Programmer

Aplikasi ini terdiri dari 3 bagian, semuanya GRATIS:
1. **Aplikasi** (file di folder ini) – ditaruh di GitHub Pages supaya bisa dibuka dari HP.
2. **Database + login** – Supabase. Data tersimpan di akunmu dan hanya bisa dibuka dengan email + password.
3. **Auto-catat** – Shortcuts di iPhone mengirim isi notifikasi bank ke aplikasi.

Setup hanya sekali (sekitar 30 menit). Kerjakan berurutan.

---
## A. Buat database (Supabase)
1. Buka supabase.com → Sign up (boleh pakai akun Google/GitHub) → **New project**.
   - Name: bebas (mis. keuangan). Database password: buat yang kuat, simpan.
   - Region: **Singapore**. Tunggu 1–2 menit sampai selesai.
   - Bagian **Data access**: biarkan **Enable Data API** tercentang (wajib). **Enable RLS on new tables automatically** sebaiknya dicentang (pengaman tambahan). **Grant API access to new tables automatically** boleh dikosongkan, karena `supabase.sql` sudah memberi izin yang diperlukan.
2. Menu kiri **SQL Editor** → **New query** → buka file `supabase.sql`, salin SEMUA isinya, tempel, klik **Run**. Harus muncul "Success".
3. Menu kiri **Authentication → Users → Add user → Create new user**.
   - Isi email + password milikmu (inilah login aplikasi).
   - Centang **Auto Confirm User** → Create.
4. Matikan pendaftaran orang lain: **Authentication → Sign In / Providers** (atau Settings) → matikan **Allow new users to sign up** → Save.
   (Nama menu bisa sedikit beda; intinya: pendaftaran baru = OFF, supaya hanya kamu yang punya akun.)
5. Ambil dua hal ini (klik tombol **Connect** di bagian atas dashboard, atau **Project Settings → API Keys**):
   - **Project URL** (https://xxxx.supabase.co)
   - **Publishable key** (diawali `sb_publishable_…`). Ini pengganti "anon key" yang lama. Ada di tab **Publishable and secret API keys**; kalau kosong, klik **Create new API keys**.
     (Kalau di proyekmu kamu hanya menemukan "anon public" di tab **Legacy API Keys**, itu juga boleh dipakai.)
   Kunci publishable memang aman ditaruh di aplikasi: tanpa login, orang tidak bisa membaca datamu.
   JANGAN pernah memakai kunci **secret** (`sb_secret_…`) atau `service_role`.

## B. Isi config.js
Buka `config.js` dengan Notepad/TextEdit, ganti dua nilai (URL dan KEY) dengan hasil langkah A5. Simpan.

## C. Taruh aplikasi di GitHub Pages
1. github.com → Sign up → **New repository**. Nama: `keuangan`. Pilih **Public** → Create.
2. **Add file → Upload files** → seret SEMUA file dari folder ini: `index.html`, `config.js`, `sw.js`, `manifest.webmanifest`, `icon-180.png`, `icon-192.png`, `icon-512.png` (file `supabase.sql` dan `PANDUAN.md` boleh ikut/tidak). Klik **Commit changes**.
3. **Settings → Pages** → Source: **Deploy from a branch** → Branch: **main**, folder **/(root)** → Save.
4. Tunggu 1–2 menit. Alamat aplikasimu: `https://NAMAKAMU.github.io/keuangan/`
   Repository publik itu aman karena isinya hanya tampilan aplikasi; datamu ada di Supabase dan terkunci login.

## D. Pasang di iPhone
1. Buka alamat tadi di **Safari** → tombol **Bagikan** → **Tambah ke Layar Utama**.
2. Buka dari ikon di layar utama → login dengan email + password Supabase.
3. Kalau mau memindahkan data dari tracker lama: di tracker lama klik **Backup JSON**, lalu di aplikasi baru **Pengaturan → Impor cadangan JSON**.

---
## E. Auto-catat dari notifikasi (iPhone Shortcuts)
Di aplikasi: **Pengaturan → Auto-catat → Buat token**. Di sana ada URL, apikey, dan token yang bisa disalin.

Di app **Shortcuts**:
1. Tab **Automation** → **+** → pilih pemicu **Notification** (Notifikasi) → pilih aplikasi bank/e-wallet-mu.
2. Tambah aksi **Get Contents of URL**:
   - URL: tempel dari Pengaturan.
   - Method: **POST**.
   - Headers: `apikey` = (kunci publishable), `Content-Type` = `application/json`. Tidak perlu header Authorization.
   - Request Body: **JSON**, tambah dua isian teks: `p_token` = (token kamu), `p_raw` = **isi notifikasi** (pilih variabel yang berisi teks notifikasi, biasanya "Shortcut Input"/"Message").
3. (Opsional) tambah **Show Notification** berisi hasilnya, agar kamu langsung melihat "Pengeluaran Rp … tercatat".
4. Di akhir, matikan **Ask Before Running** bila ada. Kalau iPhone-mu tetap meminta konfirmasi, kamu cukup mengetuk "Jalankan" tiap ada notifikasi.

Hal yang perlu dites di HP-mu (aku belum bisa mengujinya langsung):
- apakah teks notifikasi benar-benar terkirim ke `p_raw`,
- apakah otomatisasinya jalan sendiri atau minta ketukan.

Cadangan jika pemicu Notification tidak cocok: pakai pemicu **Message** (SMS bank) atau **Transaction** (Apple Pay), atau tempel teksnya di **Pengaturan → Tes: tempel teks notifikasi**.

Aturan kategori: **Pengaturan → Aturan kategori otomatis**. Contoh: kata kunci `gofood, grab, kopi` → Makanan. Tanpa aturan, kategorinya "Lainnya" dan bisa kamu ubah lewat Riwayat.

---
## F. Pemakaian sehari-hari
- **＋** (tombol bulat di tengah bawah): catat transaksi. Ketik nominal (otomatis berformat rupiah), pilih kategori, **Simpan**.
- Kategori "Lainnya": muncul kolom untuk menulis kategori baru.
- **Riwayat**: cari, filter kategori, filter tanggal. Ketuk transaksi untuk mengubah/menghapus (selalu ada konfirmasi).
- **Target**: buat target tabungan; tombol **Setor** mencatat setoran sebagai pengeluaran ke target itu.
- **Beranda**: saldo, ringkasan hari/minggu/bulan, insight, target.
- **Pengaturan**: tema (Elegan/Shinobi/Sport Car), bahasa, ekspor Excel, Reset All.
- Transaksi dari auto-catat punya label **Otomatis**. Aplikasi memeriksa data baru tiap ±10 detik saat dibuka.

## G. Memperbarui aplikasi
Upload ulang file yang berubah di GitHub (Add file → Upload files, timpa). Di HP, tutup aplikasi lalu buka dua kali agar versi baru terpakai.

## H. Keamanan singkat
- Hanya akun yang kamu buat yang bisa membaca/mengubah data (diatur di database).
- Token auto-catat hanya bisa MENAMBAH transaksi, tidak bisa membaca. Kalau curiga bocor: **Buat token baru** lalu perbarui Shortcut.
- Proyek Supabase gratis di-pause bila seminggu tidak ada aktivitas. Data tetap aman; tinggal klik "Restore" di dashboard Supabase.

## I. Jika ada pesan error saat login
- **"Invalid path specified in request URL"** atau **"URL tidak valid"**: alamat di `config.js` salah. Isinya harus persis seperti `https://abcd.supabase.co` (ambil dari tombol **Connect** di Supabase), tanpa garis miring di akhir dan tanpa `/rest/v1`. Perbaiki di GitHub (buka `config.js` → ikon pensil → Commit).
- **"Email atau password salah"**: pakai email + password yang kamu buat di Authentication → Users (bukan akun login Supabase-mu).
- **"Tidak bisa terhubung"**: cek internet, lalu cek lagi URL di `config.js`.
- Setelah mengganti file di GitHub, tutup aplikasi sepenuhnya (geser ke atas dari app switcher) lalu buka dua kali supaya versi baru terpakai.

---
## CHECKLIST PENGUJIAN
Setup
- [ ] SQL berhasil dijalankan ("Success")
- [ ] User dibuat, pendaftaran baru dimatikan
- [ ] Alamat GitHub Pages terbuka di HP
- [ ] Login berhasil; password salah menampilkan pesan error
- [ ] Bisa dipasang ke layar utama dan terbuka layar penuh (tanpa bilah Safari)
Pencatatan
- [ ] ＋ → pengeluaran Rp 25.000 → muncul notifikasi "Tercatat" dan masuk Riwayat
- [ ] Nominal otomatis berformat 1.500.000 saat diketik
- [ ] "Lainnya" → tulis kategori baru → kategori tampil di daftar
- [ ] Pemasukan tercatat dan saldo di Beranda bertambah
- [ ] Setor ke target → progres target naik
Riwayat
- [ ] Pencarian dan filter kategori/tanggal bekerja
- [ ] Ubah transaksi → muncul konfirmasi → tersimpan
- [ ] Hapus transaksi → muncul konfirmasi → hilang
Auto-catat
- [ ] Tes tempel teks "Pembayaran Rp 25.000 ke KOPI berhasil" → tercatat dengan label Otomatis
- [ ] Notifikasi asli bank memicu Shortcut dan tercatat (catat: otomatis atau perlu ketukan)
- [ ] Notifikasi yang sama dalam 2 menit tidak tercatat dobel
- [ ] Aturan kategori bekerja (kata kunci → kategori)
Lain-lain
- [ ] Tema Elegan/Shinobi/Sport Car dan bahasa ID/EN berganti mulus
- [ ] Ekspor Excel menghasilkan file (jika gagal di layar utama, buka lewat Safari biasa)
- [ ] Impor JSON dari tracker lama berhasil
- [ ] Buka data dari HP/browser lain dengan login yang sama: datanya sama
- [ ] Mode pesawat: aplikasi tetap terbuka (data dimuat saat online lagi)
- [ ] Reset All meminta ketik RESET dan menghapus semua data
