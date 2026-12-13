# Rancangan Website Promosi & Rilis Mandiri (PWA) — MyTeam

Dokumen ini berisi rancangan lengkap, copywriting promosi, panduan PWA (*Progressive Web App*), serta template kode siap pakai untuk website resmi promosi dan distribusi APK **MyTeam** menggunakan repository terpisah **`accfd/myteam-app`** (Public + **GitHub Pages** + **GitHub Releases**).

---

## 1. Alasan Menggunakan Repository Terpisah (`accfd/myteam-app`)

Memisahkan website promosi ke repository **Public** tersendiri (`https://github.com/accfd/myteam-app`) memberikan 3 keuntungan utama dibanding menaruhnya di repo utama `accfd/MyTeam`:

1. **GitHub Pages & Releases Publik Gratis:** Pada akun GitHub Free, GitHub Pages hanya gratis untuk repo **Public**, dan file `MyTeam.apk` di **GitHub Releases** dapat langsung diunduh mahasiswa tanpa harus login GitHub.
2. **Tidak Memicu Redeploy Vercel Backend:** Repo `accfd/MyTeam` terhubung ke Vercel lewat `vercel.json` di root untuk API backend. Memisahkannya menjaga backend Vercel tidak ikut ter-deploy ulang tiap kali mengedit teks website promosi.
3. **Ekosistem APK Tetap Bersih:** Kode Flutter (`lib/`, `android/`, `web/`) tidak tercampur dengan aset halaman landing promosi.

- **URL Website Promosi (GitHub Pages):** `https://accfd.github.io/myteam-app/`
- **URL Unduhan Resmi APK (GitHub Releases):** `https://github.com/accfd/myteam-app/releases/latest/download/MyTeam.apk`

---

## 2. Identitas Visual & Konsep Promosi (Serasi dengan APK MyTeam)

Website promosi dirancang agar terasa menyatu dengan tampilan **Claymorphism** aplikasi Android **MyTeam**:

- **Palet Warna Resmi (`lib/ui/core/theme/app_colors.dart`):**
  - **Canvas Gradient:** `#EFF3F9` → `#E3E9F4`
  - **Clay Card:** gradient `#FFFFFF` → `#F8FAFD`, border putih lembut `1.5px`, *double soft shadow*, `border-radius: 28px–32px`
  - **Primary Navy (Judul & CTA Utama):** `#1E3A6E` → `#10284E`
  - **Secondary Gold (Badge & Aksen):** `#FDE68A` → `#F6C453` → `#D99B26`
  - **Tertiary Blue:** `#2B6CB0`
- **Balon-Balon 3D Mengambang (`ClayOrb` CSS):**
  - Menggunakan bola-bola 3D gradien radial biru/navy (`#93C5FD → #60A5FA → #1A3564 → #1E3A6E`) dan emas (`#FDE68A → #F6C453 → #D99B26`) dengan animasi melayang halus (`float`) di sekitar kartu Hero dan section utama — identik dengan layar Splash, Onboarding, Login, dan Register di aplikasi.
- **Responsif & Mendukung PWA:**
  - *Single-page responsive* (nyaman di layar HP `360px` hingga desktop `1080px`).
  - Dilengkapi `manifest.webmanifest`, `sw.js` (*Service Worker* cache offline), dan tombol instalasi PWA dinamis (`beforeinstallprompt`) dengan **path relatif (`./...`)** agar berjalan mulus di sub-path `/myteam-app/`.

---

## 3. Struktur & Copywriting Website Promosi

1. **Navbar Ringkas (Sticky Clay/Glass):**
   - Logo resmi `MyTeam` + nama **MyTeam**
   - Navigasi: `Fitur` · `Keunggulan` · `Cara Instal` · Tombol pill `Unduh APK`
2. **Hero Section (Hook Promosi + Ilustrasi + CTA):**
   - **Badge Pil (Gold):** `Platform Kolaborasi Mahasiswa UNAND • Gratis`
   - **Headline:** *Temukan Tim Terbaik, Wujudkan Prestasi Kampus*
   - **Subheadline:** *Cari rekan lomba GEMASTIK, PKM, penelitian, hingga proyek teknologi di Universitas Andalas berdasarkan keahlian, minat, dan pengalaman nyata.*
   - **CTA Utama:** **`Unduh MyTeam.apk (v1.0.0)`** (`Android 7.0+ (arm64) • 22.3 MB • Gratis`)
   - **CTA Sekunder:** `Panduan Instal` + tombol otomatis **`Pasang Web App`** (muncul bila browser mendukung install PWA).
   - **Kartu Visual:** Menampilkan `welcome_illustration.png` di dalam bingkai Claymorphism yang dikelilingi balon 3D `ClayOrb`.
3. **Bagian 4 Fitur Unggulan (Selaras 4 Modul PRD):**
   - **01 · Profil & Portofolio Akademik:** Tampilkan bio, IPK, kontak, tautan media sosial & portofolio, minat, keahlian, pengalaman, serta riwayat tim yang diikuti dalam satu profil *showcase*.
   - **02 · Buat Tim & Kelola Rekrutmen:** Publikasikan tim lomba/penelitian/proyek lengkap dengan poster, panduan PDF, kuota per posisi, serta seleksi pelamar disertai catatan.
   - **03 · Feed Tim & Pengajuan Bergabung:** Jelajahi tim yang sedang membuka rekrutmen berdasarkan kategori dan skill, lalu lamar posisi incaranmu.
   - **04 · Pencarian Talenta & Undangan:** Cari kandidat mahasiswa lintas jurusan berdasarkan nama, NIM, prodi, keahlian, atau minat, lalu kirim undangan resmi.
4. **Bagian Keunggulan Aplikasi:**
   - **Notifikasi Real-Time Interaktif:** Terima atau tolak lamaran/undangan beserta catatan alasan langsung dari bar notifikasi atas HP.
   - **Akses Offline Pintar:** Data profil dan feed tersimpan di cache lokal sehingga tetap dapat dibuka saat jaringan tidak stabil.
   - **4 Alur Notifikasi Terstruktur:** Undangan masuk, lamaran masuk, hasil keputusan lamaran, hingga respons undangan.
5. **Cara Kerja (3 Langkah) & Panduan Instalasi `MyTeam.apk` (4 Langkah):**
   - 3 langkah mulai kolaborasi: *Lengkapi Profil → Buat Tim / Cari Peluang → Terima Notifikasi & Berkolaborasi.*
   - 4 langkah instal APK di Android: *Unduh `MyTeam.apk` → Buka dari folder Downloads → Aktifkan "Izinkan dari sumber ini" → Ketuk Instal.*
6. **Info Rilis & Footer:**
   - Versi `v1.0.0`, target `android-arm64`, ukuran `22.3 MB`, dan kredit `© 2026 Tim Pengembang MyTeam • Universitas Andalas`.

---

## 4. Struktur Folder Repository `accfd/myteam-app`

Buat repository **Public** baru bernama `myteam-app` dengan struktur berikut:

```text
myteam-app/
├── index.html
├── manifest.webmanifest
├── sw.js
└── assets/
    ├── logo-MyTeam.png              <- salin dari assets/images/logo-MyTeam.png
    ├── welcome_illustration.png     <- salin dari assets/images/welcome_illustration.png
    ├── favicon.png                  <- salin dari web/favicon.png
    └── icons/
        ├── Icon-192.png             <- salin dari web/icons/Icon-192.png
        ├── Icon-512.png             <- salin dari web/icons/Icon-512.png
        ├── Icon-maskable-192.png    <- salin dari web/icons/Icon-maskable-192.png
        └── Icon-maskable-512.png    <- salin dari web/icons/Icon-maskable-512.png
```

---

## 5. Kode Siap Pakai Website Promosi PWA

### 5.1 `index.html`

```html
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MyTeam — Platform Kolaborasi &amp; Rekrutmen Tim Mahasiswa UNAND</title>
  <meta name="description" content="Temukan rekan lomba GEMASTIK, PKM, penelitian, dan proyek teknologi di Universitas Andalas. Unduh aplikasi Android MyTeam gratis." />
  <meta name="theme-color" content="#10284E" />
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <meta name="apple-mobile-web-app-status-bar-style" content="default" />
  <meta name="apple-mobile-web-app-title" content="MyTeam" />

  <!-- OpenGraph Preview untuk WhatsApp / Sosial Media -->
  <meta property="og:type" content="website" />
  <meta property="og:title" content="MyTeam — Temukan Tim Terbaikmu di Kampus" />
  <meta property="og:description" content="Platform pencarian rekan tim lomba, riset, dan proyek mahasiswa Universitas Andalas. Unduh MyTeam.apk sekarang!" />
  <meta property="og:image" content="./assets/icons/Icon-512.png" />

  <link rel="icon" type="image/png" href="./assets/favicon.png" />
  <link rel="apple-touch-icon" href="./assets/icons/Icon-192.png" />
  <link rel="manifest" href="./manifest.webmanifest" />

  <style>
    :root {
      --bg-top: #EFF3F9;
      --bg-bottom: #E3E9F4;
      --card-top: #FFFFFF;
      --card-bottom: #F8FAFD;
      --inset-bg: #E6ECF5;
      --primary: #10284E;
      --primary-start: #1E3A6E;
      --primary-container: #DCE6F7;
      --gold-light: #FDE68A;
      --gold-mid: #F6C453;
      --gold-deep: #D99B26;
      --gold-bg: #FFF3D6;
      --gold-text: #523A00;
      --tertiary: #2B6CB0;
      --tertiary-bg: #DCEEFF;
      --text: #0F1D36;
      --text-muted: #404959;
      --text-subtle: #6E7A8E;
      --outline: #D6DFEC;
      --shadow-navy: 0 20px 44px -10px rgba(16, 40, 78, 0.14), 0 8px 18px -6px rgba(16, 40, 78, 0.08);
      --shadow-highlight: inset 0 2px 3px rgba(255, 255, 255, 0.95);
    }

    * { box-sizing: border-box; margin: 0; padding: 0; }
    html { scroll-behavior: smooth; }

    body {
      font-family: 'Plus Jakarta Sans', 'Segoe UI', system-ui, -apple-system, sans-serif;
      background: linear-gradient(180deg, var(--bg-top) 0%, var(--bg-bottom) 100%);
      color: var(--text);
      line-height: 1.6;
      min-height: 100vh;
      overflow-x: hidden;
      position: relative;
    }

    /* Balon 3D Mengambang (ClayOrb) */
    .orb-layer {
      position: fixed;
      inset: 0;
      pointer-events: none;
      z-index: 0;
      overflow: hidden;
    }

    .clay-orb {
      position: absolute;
      border-radius: 9999px;
      pointer-events: none;
      animation: floatOrb 7s ease-in-out infinite;
    }

    .clay-orb.navy {
      background: radial-gradient(circle at 32% 28%, #93C5FD 0%, #60A5FA 28%, #1A3564 72%, #1E3A6E 100%);
      box-shadow:
        0 20px 38px rgba(16, 40, 78, 0.24),
        inset -6px -8px 16px rgba(15, 29, 54, 0.35),
        inset 6px 6px 14px rgba(255, 255, 255, 0.45);
    }

    .clay-orb.gold {
      background: radial-gradient(circle at 32% 28%, var(--gold-light) 0%, var(--gold-mid) 48%, var(--gold-deep) 100%);
      box-shadow:
        0 18px 34px rgba(217, 155, 38, 0.25),
        inset -5px -6px 14px rgba(138, 93, 0, 0.25),
        inset 6px 6px 14px rgba(255, 255, 255, 0.65);
    }

    .orb-1 { width: 120px; height: 120px; top: 72px; left: -36px; animation-delay: 0s; opacity: 0.85; }
    .orb-2 { width: 76px; height: 76px; top: 130px; right: 4%; animation-delay: 1.4s; opacity: 0.9; }
    .orb-3 { width: 92px; height: 92px; bottom: 18%; left: 3%; animation-delay: 2.3s; opacity: 0.78; }
    .orb-4 { width: 132px; height: 132px; bottom: -28px; right: -24px; animation-delay: 0.9s; opacity: 0.85; }

    @keyframes floatOrb {
      0%, 100% { transform: translateY(0px) scale(1); }
      50% { transform: translateY(-14px) scale(1.03); }
    }

    .container {
      position: relative;
      z-index: 1;
      max-width: 1040px;
      margin: 0 auto;
      padding: 18px 20px 64px;
    }

    /* Clay Card Base */
    .clay-card {
      background: linear-gradient(145deg, var(--card-top), var(--card-bottom));
      border: 1.5px solid rgba(255, 255, 255, 0.92);
      border-radius: 30px;
      box-shadow: var(--shadow-navy), var(--shadow-highlight);
    }

    .clay-inset {
      background: linear-gradient(145deg, var(--inset-bg), #F4F7FC);
      border: 1px solid rgba(255, 255, 255, 0.75);
      border-radius: 20px;
      box-shadow: inset 0 3px 8px rgba(16, 40, 78, 0.08);
    }

    /* Navbar */
    .navbar {
      position: sticky;
      top: 14px;
      z-index: 20;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 12px 18px;
      margin-bottom: 28px;
      border-radius: 9999px;
      backdrop-filter: blur(12px);
      background: rgba(248, 250, 253, 0.88);
    }

    .brand {
      display: flex;
      align-items: center;
      gap: 10px;
      text-decoration: none;
      color: var(--primary);
      font-weight: 800;
      font-size: 1.15rem;
      letter-spacing: -0.02em;
    }

    .brand img {
      width: 38px;
      height: 38px;
      border-radius: 12px;
      object-fit: contain;
      background: #fff;
      padding: 3px;
      box-shadow: 0 6px 14px rgba(16, 40, 78, 0.14);
    }

    .nav-links {
      display: flex;
      align-items: center;
      gap: 18px;
    }

    .nav-links a {
      text-decoration: none;
      color: var(--text-muted);
      font-weight: 600;
      font-size: 0.92rem;
      transition: color 0.15s ease;
    }

    .nav-links a:hover { color: var(--primary); }

    .nav-cta {
      background: linear-gradient(180deg, var(--primary-start), var(--primary));
      color: #fff !important;
      padding: 9px 18px;
      border-radius: 9999px;
      box-shadow: 0 8px 18px rgba(16, 40, 78, 0.25);
    }

    /* Hero */
    .hero-wrap {
      position: relative;
      margin-bottom: 36px;
    }

    .hero {
      position: relative;
      display: grid;
      grid-template-columns: 1.15fr 0.85fr;
      align-items: center;
      gap: 28px;
      padding: 36px 32px;
      overflow: visible;
    }

    .hero-orb-tl { width: 62px; height: 62px; top: -22px; left: -18px; z-index: 2; }
    .hero-orb-tr { width: 42px; height: 42px; top: -14px; right: 24px; z-index: 2; animation-delay: 1.1s; }
    .hero-orb-br { width: 52px; height: 52px; bottom: -18px; right: -14px; z-index: 2; animation-delay: 2s; }

    .pill-gold {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      padding: 7px 14px;
      border-radius: 9999px;
      background: var(--gold-bg);
      color: var(--gold-text);
      font-size: 0.82rem;
      font-weight: 700;
      margin-bottom: 16px;
      box-shadow: inset 0 1px 2px rgba(255, 255, 255, 0.8);
    }

    h1 {
      font-size: clamp(1.8rem, 3.8vw, 2.55rem);
      line-height: 1.18;
      letter-spacing: -0.025em;
      color: var(--primary);
      margin-bottom: 14px;
    }

    .hero-desc {
      color: var(--text-muted);
      font-size: 1rem;
      margin-bottom: 24px;
    }

    .cta-group {
      display: flex;
      flex-wrap: wrap;
      gap: 12px;
      align-items: center;
    }

    .btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 9px;
      text-decoration: none;
      font-weight: 700;
      font-size: 0.98rem;
      padding: 15px 24px;
      border-radius: 9999px;
      border: none;
      cursor: pointer;
      transition: transform 0.16s ease, box-shadow 0.16s ease;
    }

    .btn:hover { transform: translateY(-2px); }

    .btn-primary {
      background: linear-gradient(180deg, var(--primary-start), var(--primary));
      color: #fff;
      box-shadow: 0 12px 26px rgba(16, 40, 78, 0.28), inset 0 2px 3px rgba(255, 255, 255, 0.24);
    }

    .btn-secondary {
      background: linear-gradient(145deg, #FFFFFF, #F0F4FA);
      color: var(--primary);
      border: 1.5px solid var(--outline);
      box-shadow: 0 8px 18px rgba(16, 40, 78, 0.08);
    }

    .btn-pwa {
      display: none;
      background: linear-gradient(180deg, var(--gold-mid), var(--gold-deep));
      color: #261A00;
      box-shadow: 0 10px 22px rgba(217, 155, 38, 0.28);
    }

    .apk-meta {
      margin-top: 14px;
      font-size: 0.84rem;
      color: var(--text-subtle);
      font-weight: 600;
    }

    .hero-visual {
      padding: 16px;
      border-radius: 28px;
      text-align: center;
    }

    .hero-visual img {
      width: 100%;
      max-width: 320px;
      aspect-ratio: 1 / 1;
      object-fit: cover;
      border-radius: 20px;
      display: block;
      margin: 0 auto;
    }

    .section-head {
      text-align: center;
      margin: 44px auto 22px;
      max-width: 640px;
    }

    .section-head h2 {
      color: var(--primary);
      font-size: clamp(1.35rem, 2.8vw, 1.85rem);
      margin-bottom: 8px;
      letter-spacing: -0.02em;
    }

    .section-head p { color: var(--text-muted); font-size: 0.96rem; }

    /* Grids */
    .grid-2 {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
      gap: 18px;
    }

    .grid-3 {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
      gap: 18px;
    }

    .feature-card {
      padding: 24px;
      border-radius: 26px;
    }

    .feature-badge {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      width: 42px;
      height: 42px;
      border-radius: 14px;
      background: var(--primary-container);
      color: var(--primary);
      font-weight: 800;
      margin-bottom: 14px;
      font-size: 0.95rem;
    }

    .feature-badge.gold {
      background: var(--gold-bg);
      color: var(--gold-text);
    }

    .feature-card h3 {
      color: var(--primary);
      font-size: 1.06rem;
      margin-bottom: 6px;
    }

    .feature-card p {
      color: var(--text-muted);
      font-size: 0.92rem;
    }

    /* Guide & Release Box */
    .guide-card {
      padding: 28px;
      margin-top: 20px;
    }

    .steps-list {
      display: grid;
      gap: 12px;
      margin-top: 16px;
      list-style: none;
    }

    .steps-list li {
      display: flex;
      align-items: flex-start;
      gap: 12px;
      padding: 14px 16px;
    }

    .step-num {
      flex-shrink: 0;
      width: 28px;
      height: 28px;
      border-radius: 9999px;
      background: linear-gradient(180deg, var(--primary-start), var(--primary));
      color: #fff;
      display: grid;
      place-items: center;
      font-size: 0.82rem;
      font-weight: 800;
    }

    .release-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
      gap: 12px;
      margin-top: 16px;
    }

    .release-item {
      padding: 14px 16px;
      text-align: center;
    }

    .release-item span {
      display: block;
      font-size: 0.78rem;
      color: var(--text-subtle);
      margin-bottom: 2px;
    }

    .release-item strong {
      color: var(--primary);
      font-size: 0.98rem;
    }

    footer {
      text-align: center;
      margin-top: 44px;
      color: var(--text-subtle);
      font-size: 0.86rem;
    }

    @media (max-width: 780px) {
      .hero {
        grid-template-columns: 1fr;
        text-align: center;
        padding: 28px 20px;
      }
      .cta-group { justify-content: center; }
      .nav-links a:not(.nav-cta) { display: none; }
      .hero-visual img { max-width: 240px; }
    }
  </style>
</head>
<body>
  <div class="orb-layer" aria-hidden="true">
    <div class="clay-orb navy orb-1"></div>
    <div class="clay-orb gold orb-2"></div>
    <div class="clay-orb gold orb-3"></div>
    <div class="clay-orb navy orb-4"></div>
  </div>

  <div class="container">
    <header class="clay-card navbar">
      <a class="brand" href="#top">
        <img src="./assets/logo-MyTeam.png" alt="Logo MyTeam" />
        <span>MyTeam</span>
      </a>
      <nav class="nav-links">
        <a href="#fitur">Fitur</a>
        <a href="#keunggulan">Keunggulan</a>
        <a href="#instal">Cara Instal</a>
        <a class="nav-cta" href="https://github.com/accfd/myteam-app/releases/latest/download/MyTeam.apk">Unduh APK</a>
      </nav>
    </header>

    <main id="top">
      <section class="hero-wrap">
        <div class="clay-orb navy hero-orb-tl" aria-hidden="true"></div>
        <div class="clay-orb gold hero-orb-tr" aria-hidden="true"></div>
        <div class="clay-orb gold hero-orb-br" aria-hidden="true"></div>

        <div class="clay-card hero">
          <div>
            <span class="pill-gold">Platform Kolaborasi Mahasiswa UNAND &bull; Gratis</span>
            <h1>Temukan Tim Terbaik, Wujudkan Prestasi Kampus</h1>
            <p class="hero-desc">
              Cari rekan lomba GEMASTIK, PKM, penelitian, hingga proyek teknologi di Universitas Andalas
              berdasarkan keahlian, minat, dan pengalaman nyata dalam satu aplikasi.
            </p>
            <div class="cta-group">
              <a
                class="btn btn-primary"
                href="https://github.com/accfd/myteam-app/releases/latest/download/MyTeam.apk"
                download="MyTeam.apk"
              >
                Unduh MyTeam.apk (v1.0.0)
              </a>
              <a class="btn btn-secondary" href="#instal">Panduan Instal</a>
              <button id="btnPwaInstall" class="btn btn-pwa" type="button">
                Pasang Web App
              </button>
            </div>
            <p class="apk-meta">Android 7.0+ (arm64) &bull; Ukuran 22.3 MB &bull; Rilis Resmi Mandiri</p>
          </div>

          <div class="clay-card hero-visual">
            <img src="./assets/welcome_illustration.png" alt="Ilustrasi Kolaborasi Mahasiswa MyTeam" />
          </div>
        </div>
      </section>

      <section id="fitur">
        <div class="section-head">
          <h2>4 Pilar Utama Aplikasi MyTeam</h2>
          <p>Dirancang khusus untuk mempermudah mahasiswa membentuk tim lintas prodi secara terstruktur.</p>
        </div>
        <div class="grid-2">
          <article class="clay-card feature-card">
            <div class="feature-badge">01</div>
            <h3>Profil &amp; Portofolio Akademik</h3>
            <p>Tampilkan bio, IPK, kontak WhatsApp, tautan portofolio, minat, keahlian, pengalaman kegiatan, serta daftar tim yang diikuti dalam satu profil <em>showcase</em>.</p>
          </article>
          <article class="clay-card feature-card">
            <div class="feature-badge gold">02</div>
            <h3>Buat Tim &amp; Kelola Rekrutmen</h3>
            <p>Publikasikan tim lomba, penelitian, atau proyek lengkap dengan poster, panduan PDF, kuota per posisi, serta seleksi pelamar disertai catatan.</p>
          </article>
          <article class="clay-card feature-card">
            <div class="feature-badge">03</div>
            <h3>Feed Tim &amp; Pengajuan Bergabung</h3>
            <p>Saring tim terbuka sesuai kategori kegiatan dan skill yang kamu kuasai, lalu ajukan lamaran langsung pada posisi yang tersedia.</p>
          </article>
          <article class="clay-card feature-card">
            <div class="feature-badge gold">04</div>
            <h3>Pencarian Talenta &amp; Undangan</h3>
            <p>Temukan kandidat mahasiswa berdasarkan nama, NIM, prodi, keahlian, atau minat, lalu kirim undangan resmi untuk bergabung ke timmu.</p>
          </article>
        </div>
      </section>

      <section id="keunggulan">
        <div class="section-head">
          <h2>Cepat, Responsif, &amp; Siap di Segala Kondisi</h2>
          <p>Dibangun agar proses rekrutmen tim tetap berjalan lancar bahkan saat sinyal kampus kurang stabil.</p>
        </div>
        <div class="grid-3">
          <article class="clay-card feature-card">
            <h3>Notifikasi Interaktif Real-Time</h3>
            <p>Terima atau tolak lamaran maupun undangan beserta catatan alasan langsung dari notifikasi HP tanpa perlu membuka banyak layar.</p>
          </article>
          <article class="clay-card feature-card">
            <h3>Akses Offline Pintar</h3>
            <p>Profil dan daftar feed tim tersimpan otomatis di cache lokal sehingga tetap dapat dibuka meskipun koneksi internet sedang terputus.</p>
          </article>
          <article class="clay-card feature-card">
            <h3>4 Alur Notifikasi Jelas</h3>
            <p>Terhubung mulus untuk undangan masuk, lamaran masuk, hasil lamaran diterima/ditolak, dan respons calon anggota.</p>
          </article>
        </div>
      </section>

      <section id="instal">
        <div class="section-head">
          <h2>Cara Instalasi MyTeam.apk di Android</h2>
          <p>Karena didistribusikan secara mandiri di luar Play Store, ikuti 4 langkah singkat berikut setelah mengunduh:</p>
        </div>
        <div class="clay-card guide-card">
          <ol class="steps-list">
            <li class="clay-inset">
              <span class="step-num">1</span>
              <div>Ketuk tombol <strong>Unduh MyTeam.apk</strong> di bagian atas halaman dan tunggu unduhan (22.3 MB) selesai.</div>
            </li>
            <li class="clay-inset">
              <span class="step-num">2</span>
              <div>Buka file <strong>MyTeam.apk</strong> melalui notifikasi browser atau aplikasi pengelola file di folder <em>Downloads</em>.</div>
            </li>
            <li class="clay-inset">
              <span class="step-num">3</span>
              <div>Jika muncul peringatan izin keamanan Android, pilih <strong>Setelan</strong> lalu aktifkan <strong>Izinkan dari sumber ini</strong> untuk browser Anda.</div>
            </li>
            <li class="clay-inset">
              <span class="step-num">4</span>
              <div>Ketuk <strong>Instal</strong>, tunggu proses selesai, lalu buka aplikasi <strong>MyTeam</strong> dan mulai berkolaborasi.</div>
            </li>
          </ol>

          <div class="release-grid">
            <div class="clay-inset release-item">
              <span>Versi Rilis</span>
              <strong>v1.0.0</strong>
            </div>
            <div class="clay-inset release-item">
              <span>Arsitektur</span>
              <strong>Android arm64</strong>
            </div>
            <div class="clay-inset release-item">
              <span>Ukuran File</span>
              <strong>22.3 MB</strong>
            </div>
            <div class="clay-inset release-item">
              <span>Minimum OS</span>
              <strong>Android 7.0+</strong>
            </div>
          </div>
        </div>
      </section>
    </main>

    <footer>
      <p>&copy; 2026 Tim Pengembang MyTeam &bull; Sistem Informasi, Universitas Andalas</p>
    </footer>
  </div>

  <script>
    if ('serviceWorker' in navigator) {
      window.addEventListener('load', () => {
        navigator.serviceWorker.register('./sw.js').catch(() => {});
      });
    }

    let deferredPrompt = null;
    const installBtn = document.getElementById('btnPwaInstall');

    window.addEventListener('beforeinstallprompt', (event) => {
      event.preventDefault();
      deferredPrompt = event;
      if (installBtn) installBtn.style.display = 'inline-flex';
    });

    if (installBtn) {
      installBtn.addEventListener('click', async () => {
        if (!deferredPrompt) return;
        deferredPrompt.prompt();
        await deferredPrompt.userChoice;
        deferredPrompt = null;
        installBtn.style.display = 'none';
      });
    }
  </script>
</body>
</html>
```

### 5.2 `manifest.webmanifest`

```json
{
  "name": "MyTeam — Kolaborasi Tim Mahasiswa UNAND",
  "short_name": "MyTeam",
  "description": "Website promosi resmi dan halaman unduhan APK MyTeam untuk mahasiswa Universitas Andalas.",
  "start_url": "./",
  "scope": "./",
  "display": "standalone",
  "orientation": "portrait-primary",
  "background_color": "#EFF3F9",
  "theme_color": "#10284E",
  "icons": [
    {
      "src": "./assets/icons/Icon-192.png",
      "sizes": "192x192",
      "type": "image/png",
      "purpose": "any"
    },
    {
      "src": "./assets/icons/Icon-512.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "any"
    },
    {
      "src": "./assets/icons/Icon-maskable-192.png",
      "sizes": "192x192",
      "type": "image/png",
      "purpose": "maskable"
    },
    {
      "src": "./assets/icons/Icon-maskable-512.png",
      "sizes": "512x512",
      "type": "image/png",
      "purpose": "maskable"
    }
  ]
}
```

### 5.3 `sw.js`

```javascript
const CACHE_NAME = 'myteam-promo-v1';
const ASSETS_TO_CACHE = [
  './',
  './index.html',
  './manifest.webmanifest',
  './assets/favicon.png',
  './assets/logo-MyTeam.png',
  './assets/welcome_illustration.png',
  './assets/icons/Icon-192.png',
  './assets/icons/Icon-512.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS_TO_CACHE))
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((key) => key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      )
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin) return;

  event.respondWith(
    caches.match(event.request).then((cached) => {
      const networkFetch = fetch(event.request)
        .then((response) => {
          if (response && response.status === 200) {
            const copy = response.clone();
            caches.open(CACHE_NAME).then((cache) => cache.put(event.request, copy));
          }
          return response;
        })
        .catch(() => cached);

      return cached || networkFetch;
    })
  );
});
```

---

## 6. Panduan Deploy ke GitHub Pages & Upload `MyTeam.apk`

1. **Buat Repository Public Baru:**
   - Buka GitHub (`accfd`) → **New repository** → isi nama **`myteam-app`** → pilih **Public** → **Create repository**.
2. **Siapkan File & Push ke `main`:**
   - Masukkan `index.html`, `manifest.webmanifest`, `sw.js`, dan folder `assets/` (salin logo, ilustrasi, favicon, dan ikon dari repo `MyTeam`).
   - Jalankan:
     ```bash
     git init
     git add .
     git commit -m "feat(web): rilis website promosi PWA MyTeam"
     git branch -M main
     git remote add origin https://github.com/accfd/myteam-app.git
     git push -u origin main
     ```
3. **Aktifkan GitHub Pages:**
   - Buka repo `accfd/myteam-app` → **Settings** → **Pages**.
   - Pada bagian **Build and deployment**:
     - **Source:** `Deploy from a branch`
     - **Branch:** `main` dan folder `/ (root)` → klik **Save**.
   - Tunggu ±1 menit hingga alamat website aktif di:
     **`https://accfd.github.io/myteam-app/`**
4. **Upload File `MyTeam.apk` ke GitHub Releases:**
   - Pastikan APK terbaru sudah di-build:
     ```cmd
     flutter build apk --release --no-pub --target-platform android-arm64 && copy /Y build\app\outputs\flutter-apk\app-release.apk build\app\outputs\flutter-apk\MyTeam.apk
     ```
   - Buka repo `accfd/myteam-app` → menu **Releases** (kanan) → **Create a new release**.
   - Buat tag `v1.0.0`, isi judul rilis `MyTeam v1.0.0 (Android arm64)`, lalu drag-and-drop file **`MyTeam.apk`** (`22.3 MB`) ke area upload binary.
   - Klik **Publish release**. Tombol **Unduh MyTeam.apk** di website otomatis mengarah ke `https://github.com/accfd/myteam-app/releases/latest/download/MyTeam.apk`.
5. **Verifikasi PWA & Responsif:**
   - Buka `https://accfd.github.io/myteam-app/` di Chrome Android atau Desktop → periksa menu browser **Install app / Tambahkan ke layar utama** muncul, dan tes klik tombol **Unduh MyTeam.apk**.
