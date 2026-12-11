# Rancangan Website Rilis Mandiri — MyTeam (Direct APK Download)

Dokumen ini berisi rancangan, konten, dan template kode siap pakai untuk website resmi distribusi aplikasi **MyTeam** secara mandiri (tanpa Google Play Store), sehingga mahasiswa Universitas Andalas dapat mengenal aplikasi dan langsung mengunduh serta menginstal file `.apk` di perangkat Android mereka.

---

## 1. Struktur Halaman Website (Single-Page Landing)

Website dirancang ringkas dalam 1 halaman agar ringan diakses dari browser HP mahasiswa:

1. **Navbar Ringkas:** Logo + Nama **MyTeam**, tautan cepat (*Fitur*, *Cara Instal*, tombol *Unduh APK*).
2. **Hero Section (Pengenalan & Tombol Utama):**
   * Tagline: *"Temukan Rekan Tim Terbaikmu di Lingkungan Kampus."*
   * Penjelasan singkat: Platform kolaborasi mahasiswa Universitas Andalas untuk mencari anggota lomba, proyek, maupun penelitian berdasarkan minat dan keahlian terverifikasi.
   * **Tombol CTA Utama:** **`Unduh MyTeam (.apk)`** — menampilkan versi rilis, ukuran file (`~21 MB`), dan minimum OS (`Android 7.0+ / minSdk 24`).
3. **Bagian Fitur Unggulan MyTeam:**
   * **Profil & Portofolio Mahasiswa:** Kelola biodata, IPK, keahlian, minat, dan pengalaman.
   * **Manajemen Tim & Rekrutmen:** Buat tim lomba/riset, unggah poster & buku panduan PDF, kelola kuota posisi, dan seleksi pelamar.
   * **Pencarian Talenta & Feed Tim:** Jelajahi tim terbuka serta undang kandidat yang sesuai.
   * **Notifikasi Real-Time Interaktif:** Terima push notification lamaran/undangan dan berikan keputusan langsung dari notifikasi.
4. **Panduan Instalasi APK di Android (Non-Play Store):**
   * Langkah 1: Ketuk tombol **Unduh MyTeam (.apk)** lalu tunggu unduhan selesai.
   * Langkah 2: Buka file `MyTeam-release.apk` dari notifikasi browser atau folder *Downloads*.
   * Langkah 3: Jika muncul peringatan keamanan, pilih **Setelan / Settings** → aktifkan **Izinkan dari sumber ini (*Allow from this source*)** untuk browser Anda.
   * Langkah 4: Ketuk **Instal (Install)** dan buka aplikasi **MyTeam**.
5. **Info Rilis & Verifikasi Keamanan:**
   * Menampilkan nomor versi (`v1.0.0`), tanggal rilis, catatan pembaruan (*changelog*), dan checksum `SHA-256` dari file `app-release.apk.sha1` agar pengguna yakin file asli dan tidak dimodifikasi.

---

## 2. Cara Menyimpan File `.apk` & Hosting Gratis

Karena ukuran file `app-release.apk` sekitar ~20–25 MB, cara paling rapi dan gratis adalah:

1. **Simpan `.apk` di GitHub Releases (Gratis & Cepat):**
   * Build APK rilis:
     ```bash
     flutter build apk --release --target-platform android-arm64
     ```
   * Buka repository GitHub → menu **Releases** → **Draft a new release** → buat tag misalnya `v1.0.0`.
   * Upload file `build/app/outputs/flutter-apk/app-release.apk` (ubah namanya menjadi `MyTeam-v1.0.0.apk`).
   * Publish release, lalu salin URL unduhan langsungnya (format: `https://github.com/<username>/<repo>/releases/download/v1.0.0/MyTeam-v1.0.0.apk`).
2. **Deploy Website ke Vercel atau GitHub Pages:**
   * Buat folder terpisah (atau branch `gh-pages`), taruh file `index.html` di bawah ini, lalu ganti `APK_DOWNLOAD_URL` dengan link dari GitHub Releases.

---

## 3. Template Kode Website (`index.html`)

Kode berikut sudah disesuaikan dengan palet warna **MyTeam** (biru navy `#0F2D52`, hijau/biru aksen, dan emas `#F59E0B`) serta responsif untuk layar HP:

```html
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MyTeam — Unduh Aplikasi Resmi Mahasiswa UNAND</title>
  <style>
    :root {
      --bg: #f4f7fb;
      --surface: #ffffff;
      --primary: #0f2d52;
      --accent: #059669;
      --gold: #f59e0b;
      --text: #1e293b;
      --muted: #64748b;
      --radius: 24px;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.6;
    }
    .container { max-width: 960px; margin: 0 auto; padding: 24px 20px 64px; }
    header {
      display: flex; align-items: center; justify-content: space-between;
      margin-bottom: 40px;
    }
    .brand { display: flex; align-items: center; gap: 12px; font-weight: 800; font-size: 1.25rem; color: var(--primary); }
    .brand-badge {
      width: 42px; height: 42px; border-radius: 14px;
      background: linear-gradient(135deg, var(--primary), #1d4ed8);
      color: #fff; display: grid; place-items: center; font-weight: 800;
      box-shadow: 0 8px 20px rgba(15, 45, 82, 0.25);
    }
    .hero {
      background: var(--surface);
      border-radius: 32px;
      padding: 40px 28px;
      text-align: center;
      box-shadow: 0 20px 45px rgba(15, 45, 82, 0.08);
      margin-bottom: 32px;
    }
    .pill {
      display: inline-block; padding: 6px 14px; border-radius: 999px;
      background: #fef3c7; color: #92400e; font-size: 0.85rem; font-weight: 700;
      margin-bottom: 16px;
    }
    h1 { font-size: clamp(1.75rem, 4vw, 2.5rem); color: var(--primary); margin-bottom: 12px; }
    .hero p { max-width: 620px; margin: 0 auto 28px; color: var(--muted); }
    .btn-download {
      display: inline-flex; align-items: center; gap: 10px;
      background: linear-gradient(135deg, var(--accent), #047857);
      color: #fff; text-decoration: none; font-weight: 700; font-size: 1.05rem;
      padding: 16px 28px; border-radius: 999px;
      box-shadow: 0 12px 26px rgba(5, 150, 105, 0.3);
      transition: transform 0.15s ease;
    }
    .btn-download:hover { transform: translateY(-2px); }
    .meta { margin-top: 14px; font-size: 0.85rem; color: var(--muted); }
    .grid {
      display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
      gap: 16px; margin-bottom: 32px;
    }
    .card {
      background: var(--surface); border-radius: var(--radius); padding: 22px;
      box-shadow: 0 10px 25px rgba(15, 45, 82, 0.05);
    }
    .card h3 { color: var(--primary); margin-bottom: 6px; font-size: 1.05rem; }
    .card p { font-size: 0.92rem; color: var(--muted); }
    .guide {
      background: var(--surface); border-radius: var(--radius); padding: 28px;
      box-shadow: 0 10px 25px rgba(15, 45, 82, 0.05);
    }
    .guide h2 { color: var(--primary); margin-bottom: 14px; font-size: 1.25rem; }
    .guide ol { padding-left: 20px; color: var(--text); }
    .guide li { margin-bottom: 8px; }
    footer { text-align: center; margin-top: 36px; font-size: 0.85rem; color: var(--muted); }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div class="brand">
        <div class="brand-badge">MT</div>
        <span>MyTeam</span>
      </div>
      <span style="font-size: 0.9rem; color: var(--muted);">Versi 1.0.0 • Android</span>
    </header>

    <section class="hero">
      <span class="pill">Rilis Resmi Kampus • Android APK</span>
      <h1>Cari Rekan Tim Lomba &amp; Proyek Jadi Lebih Mudah</h1>
      <p>
        MyTeam membantu mahasiswa Universitas Andalas menemukan anggota tim yang tepat
        berdasarkan keahlian, mengelola rekrutmen tim, hingga menerima notifikasi interaktif secara real-time.
      </p>
      <a class="btn-download" href="https://github.com/accfd/MyTeam/releases/latest/download/MyTeam-v1.0.0.apk" download>
        Unduh MyTeam (.apk)
      </a>
      <div class="meta">Android 7.0+ (arm64) • Ukuran ~21 MB • Gratis</div>
    </section>

    <section class="grid">
      <div class="card">
        <h3>Kelola Tim &amp; Kuota</h3>
        <p>Buat tim lomba/riset, unggah poster &amp; panduan PDF, serta atur kebutuhan posisi anggota.</p>
      </div>
      <div class="card">
        <h3>Pencarian Talenta</h3>
        <p>Cari mahasiswa sesuai minat dan keahlian, lalu kirim undangan bergabung ke tim.</p>
      </div>
      <div class="card">
        <h3>Notifikasi Interaktif</h3>
        <p>Terima notifikasi lamaran atau undangan dan berikan keputusan langsung dari layar notifikasi.</p>
      </div>
    </section>

    <section class="guide">
      <h2>Cara Instalasi di Android</h2>
      <ol>
        <li>Ketuk tombol <strong>Unduh MyTeam (.apk)</strong> di atas hingga selesai.</li>
        <li>Buka file APK dari notifikasi browser atau folder <em>Downloads</em>.</li>
        <li>Jika muncul izin keamanan, pilih <strong>Setelan</strong> lalu aktifkan <strong>Izinkan dari sumber ini</strong>.</li>
        <li>Ketuk <strong>Instal</strong> dan mulai gunakan aplikasi MyTeam.</li>
      </ol>
    </section>

    <footer>
      &copy; 2026 Tim Pengembang MyTeam • Universitas Andalas
    </footer>
  </div>
</body>
</html>
```
