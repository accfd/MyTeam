# MyTeam

### Aplikasi Mobile Pencarian dan Pembentukan Tim Mahasiswa UNAND

MyTeam adalah aplikasi mobile berbasis Android yang membantu mahasiswa Universitas Andalas menemukan, membentuk, dan bergabung dengan tim untuk berbagai kegiatan seperti lomba, penelitian, proyek, dan kegiatan kampus lainnya.

Aplikasi ini membantu mahasiswa menemukan rekan yang sesuai berdasarkan minat, keahlian, pengalaman, dan kebutuhan suatu kegiatan tanpa harus bergantung pada berbagai grup atau media komunikasi.

---

## 📌 Latar Belakang

Mahasiswa yang ingin mengikuti kegiatan yang membutuhkan pembentukan tim masih mengalami kesulitan dalam menemukan tim atau anggota yang sesuai. Informasi mengenai mahasiswa yang mencari tim maupun mahasiswa yang membutuhkan anggota juga masih tersebar di berbagai grup dan media komunikasi.

MyTeam hadir sebagai wadah untuk mempermudah proses pencarian dan pembentukan tim secara lebih terstruktur.

---

## 🎯 Tujuan

MyTeam bertujuan untuk:

- Mempermudah mahasiswa menemukan tim yang sesuai dengan minat, keahlian, dan pengalaman.
- Mempermudah pembuat tim menemukan calon anggota yang sesuai dengan kebutuhan.
- Memperluas jangkauan pencarian tim dan anggota.
- Memfasilitasi proses pengajuan bergabung dan pengajuan kepada calon anggota.
- Memberikan informasi status pengajuan secara jelas melalui notifikasi.

---

## 👥 Target Pengguna

MyTeam ditujukan untuk mahasiswa aktif Universitas Andalas.

Pengguna dapat memiliki dua peran:

- **Pencari Tim** — mencari dan bergabung dengan tim yang sesuai.
- **Pencari Anggota** — membuat tim dan mencari anggota sesuai kebutuhan.

Satu mahasiswa dapat memiliki kedua peran tersebut sesuai dengan kegiatan yang diikutinya.

---

## ✨ Fitur Utama

### 1. Akun & Data Riwayat Diri

Pengguna dapat mengelola informasi diri, pendidikan, media sosial, minat, keahlian, pengalaman (beserta deskripsi pengalaman), serta informasi tim yang diikuti.

### 2. Pembentukan Tim

Pengguna dapat:

- Membuat tim.
- Mengisi informasi kegiatan.
- Menentukan kebutuhan anggota.
- Mengunggah dokumen pendukung seperti poster atau panduan.
- Melihat detail tim.
- Mengubah informasi tim.
- Menghapus tim.

### 3. Pencarian Tim & Pengajuan Bergabung

Pengguna sebagai pencari tim dapat:

- Melihat feed tim.
- Mencari tim.
- Memfilter tim berdasarkan kriteria tertentu.
- Melihat detail tim.
- Mengajukan permintaan bergabung.
- Melihat status pengajuan.

Pembuat tim dapat melihat, menerima, atau menolak pengajuan bergabung.

### 4. Pencarian Anggota & Pengajuan Anggota

Pembuat tim dapat mencari calon anggota berdasarkan:

- Nama pengguna.
- Keahlian.
- Pengalaman.
- Minat.

Pembuat tim juga dapat melihat informasi calon anggota dan mengirimkan permintaan untuk bergabung ke tim.

Calon anggota dapat menerima atau menolak permintaan tersebut.

### 5. Notifikasi

Sistem memberikan notifikasi terkait:

- Pembaruan data riwayat diri.
- Pengajuan bergabung ke tim.
- Pengajuan kepada calon anggota.
- Respons terhadap pengajuan.
- Perubahan status pengajuan.

---

## 🔄 Alur Utama (User Flow Ber-kode)

Aplikasi memiliki **4 Alur Pengguna Utama (2 Peran × 2 Arah Alur)** sesuai [PRD_MyTeam.md](docs/PRD_MyTeam.md):

| Kode Alur | Nama Alur | Peran Aktor | Modul Penanggung Jawab | Deskripsi Singkat |
| :---: | :--- | :---: | :---: | :--- |
| **`Alur A`** | **Pencari Tim Mengajukan ke Tim** (*Outbound Application*) | Pencari Tim | Modul 3, 2, 1 | Eksplorasi Feed tim → filter kategori/keahlian → ajukan bergabung & pantau status. |
| **`Alur B`** | **Pembuat Tim Menerima Pengajuan** (*Inbound Application*) | Pembuat Tim | Modul 2, 3, 1 | Kelola Tim Saya → tinjau pengajuan masuk & profil pelamar → terima/tolak (kuota ter-update). |
| **`Alur C`** | **Pembuat Tim Mengundang Calon Anggota** (*Outbound Invitation*) | Pembuat Tim | Modul 4, 2, 1 | Talent scouting mahasiswa → pilih tim & posisi berkuota → kirim undangan. |
| **`Alur D`** | **Calon Anggota Merespons Undangan** (*Inbound Invitation*) | Calon Anggota | Modul 4, 2, 1 | Notifikasi/Tab Status → tinjau undangan tim → terima/tolak dengan validasi kuota atomik. |

```text
                               ┌──────────────┐
                               │   Open App   │
                               └──────┬───────┘
                                      │
                               ┌──────▼───────┐
                               │  Daftar/Login│ (NIM & Kata Sandi)
                               └──────┬───────┘
                                      │
                               ┌──────▼───────┐
                               │    Beranda   │
                               └──────┬───────┘
                                      │
              ┌───────────────────────┴───────────────────────┐
              │                                               │
       ┌──────▼──────┐                                 ┌──────▼──────┐
       │ PENCARI TIM │                                 │ PEMBUAT TIM │
       └──────┬──────┘                                 └──────┬──────┘
              │                                               │
    [Alur A] Melamar ke Tim                         [Alur B] Kelola Lamaran
   (Feed -> Filter -> Apply Posisi)               (Review Profil -> Terima/Tolak)
              │                                               │
    [Alur D] Merespons Undangan                     [Alur C] Mengundang Kandidat
    (Tinjau Tim -> Validasi Kuota)               (Talent Scouting -> Kirim Undangan)
              │                                               │
              └───────────────────────┬───────────────────────┘
                                      │
                               ┌──────▼───────┐
                               │  Notifikasi  │ (In-App Inbox & FCM Push)
                               └──────────────┘
```

---

## 📚 Dokumen Spesifikasi Proyek (`docs/`)

Seluruh dokumen perancangan dan spesifikasi teknis dikelompokkan rapi di dalam folder [`docs/`](docs/):

| Dokumen | Berkas | Deskripsi |
| :--- | :--- | :--- |
| **Product Requirements Document (PRD)** | [`docs/PRD_MyTeam.md`](docs/PRD_MyTeam.md) | Spesifikasi kebutuhan fungsional (FR-01 s.d FR-25), non-functional, kodifikasi User Flow (Alur A–D), dan matriks antar modul. |
| **Rencana Refactoring Arsitektur** | [`docs/refactoring_plan_myteam.md`](docs/refactoring_plan_myteam.md) | Panduan migrasi ke Layered MVVM + Repository, `Result<T>`, `Command`, `MultiProvider` DI, dan piramida testing. |
| **Materi Arsitektur Flutter (PAM)** | [`docs/materi_arsitektur_aplikasi_flutter.md`](docs/materi_arsitektur_aplikasi_flutter.md) | Referensi perkuliahan PAM oleh Husnil Kamil (Layered MVVM, SSOT, UDF, Command Pattern). |
| **Design System Specification** | [`docs/DESIGN.md`](docs/DESIGN.md) | Panduan sistem desain *Academic Emerald Synergy*, token warna Unand Emerald, tipografi Inter, dan komponen UI. |
| **API Specification Contract** | [`docs/api_specification_contract.md`](docs/api_specification_contract.md) | Kontrak endpoint RESTful JSON, header autentikasi JWT, payload form-data, dan traceability matriks FR ke endpoint. |
| **Database ERD & DBML** | [`docs/erd_myteam.dbml`](docs/erd_myteam.dbml) | Relasi 13 tabel basis data MySQL, spesifikasi constraint relasional cascading, dan kamus data. |
| **Skema SQL Database** | [`docs/schema_myteam.sql`](docs/schema_myteam.sql) | DDL migrasi 13 tabel database MySQL pendukung sistem. |
| **Seeder Dummy Data** | [`docs/dummy_seed_myteam.sql`](docs/dummy_seed_myteam.sql) | Data akun simulasi 4 mahasiswa pengembang dan relasi tim nyata. |

---

## 🛠️ Teknologi

| Teknologi | Keterangan |
|---|---|
| Flutter & Dart | Framework aplikasi mobile berbasis Layered MVVM + Repository (`Provider`, `Result`, `Command`) |
| Android | Platform target utama (Minimum SDK 24 / Android 7.0+) |
| Firebase Cloud Messaging (FCM) | Push notification Android berbasis Installation ID (FID) pada *foreground*, *background*, dan *terminated* |
| Node.js & Express | Backend RESTful API server (deployed di Vercel Serverless) |
| TiDB Cloud (MySQL) | Basis data relasional cloud (13 tabel + penyimpanan `LONGBLOB` dokumen tim) |
| Git & GitHub | Version control dan kolaborasi repository |
| Figma | Perancangan UI/UX berbasis Academic Emerald Synergy |

---

## 📱 Platform

- Android
- Minimum Android 7.0 (Nougat, API Level 24 — `minSdk = 24`)

---

## 📂 Struktur Project

Struktur project mengikuti arsitektur **Layered MVVM + Repository** (UI dikelompokkan *per fitur*, Data dikelompokkan *per tipe*):

```text
MyTeam/
├── android/                   # Konfigurasi native Android (minSdk 24, FCM metadata, izin kamera/penyimpanan)
├── assets/                    # Aset gambar & logo resmi (assets/images/logo-MyTeam.png)
├── backend/                   # Server Node.js & Express RESTful API (Vercel + TiDB Cloud)
│   ├── src/
│   │   ├── config/            # Konfigurasi DB & setupDb seeder
│   │   ├── middleware/        # JWT auth & error handling
│   │   ├── routes/            # Endpoint per modul (auth, profile, teams, applications, members, notifications)
│   │   └── utils/             # Utilitas validasi kuota posisi
│   └── server.js
├── docs/                      # Dokumen spesifikasi, PRD, Desain, API, ERD, & rencana refactoring
├── lib/                       # Source code Flutter (Layered MVVM + Repository)
│   ├── config/                # app_config, api_endpoints, app_constants, storage_keys
│   ├── routing/               # app_router.dart (navigasi terpusat)
│   ├── utils/                 # result.dart, command.dart, app_logger.dart, date_formatter.dart, validators.dart
│   ├── data/                  # DATA LAYER (per tipe)
│   │   ├── model/             # Immutable models + factory fromJson/toJson
│   │   ├── services/          # api_client, local_storage_service, fcm_notification_service, & service modul
│   │   └── repositories/      # Interface + *Remote Repository (SSOT & in-memory cache)
│   ├── ui/                    # UI LAYER (per fitur)
│   │   ├── core/              # Tema (app_colors, app_text_styles, app_theme) & MainHeaderAppBar
│   │   ├── auth/              # Splash, Login, Register (view_models & widgets)
│   │   ├── profile/           # Profil & riwayat diri (Modul 1)
│   │   ├── team_management/   # Buat, kelola, edit, hapus tim & upload kamera/galeri/PDF (Modul 2)
│   │   ├── team_feed/         # Feed tim, filter, detail & pengajuan bergabung (Modul 3)
│   │   ├── talent_search/     # Pencarian calon anggota & kirim undangan (Modul 4)
│   │   ├── status/            # Status Hub (Lamaran Saya & Undangan Masuk)
│   │   └── notifications/     # Pusat Notifikasi & banner FCM Installation ID (FID)
│   ├── firebase_options.dart  # Konfigurasi Firebase (generated via flutterfire configure)
│   └── main.dart              # Entry point, Firebase init, background handler, & MultiProvider DI
├── testing/                   # Fakes repository untuk unit/widget testing terisolasi
│   └── fakes/
├── test/                      # Unit test, widget test, & lifecycle test
│   ├── unit/
│   ├── widget/
│   └── features/
├── pubspec.yaml               # Dependensi Flutter
└── README.md                  # Dokumentasi utama repositori
```

---

## 👨‍💻 Tim Pengembang & PIC Modul

| Nama Mahasiswa | NIM | Penanggung Jawab (PIC) | Cakupan Modul & Kebutuhan Fungsional |
|---|---|:---:|---|
| **Fuadi Dhiyaulhaq** | 2411522001 | **Modul 1** | **Pengelolaan Data Riwayat Diri (Profil) & Autentikasi**<br>Biodata akademik, kontak, IPK, keahlian, minat, pengalaman, media sosial, riwayat tim diikuti, dan autentikasi (FR-01 s.d FR-07). |
| **Nayla Puspita Sari** | 2411521007 | **Modul 2** | **Pembuatan & Pengelolaan Tim**<br>Form buat tim baru, upload poster/panduan lomba via native picker, kelola detail tim, edit, serta hapus tim (FR-08 s.d FR-12). |
| **Rafa Gian Atthari** | 2411522014 | **Modul 3** | **Pencarian Tim & Pengajuan Bergabung**<br>Feed tim/lomba terbaru, filter multi-kriteria, detail tim, form apply posisi & pesan motivasi, review pelamar, dan tracking status (FR-13 s.d FR-20). |
| **Diva Ramadhani** | 2411521017 | **Modul 4** | **Pencarian Anggota & Pengajuan Anggota**<br>Talent scouting mahasiswa berdasarkan skill/minat/nama, profil kandidat, kirim undangan bergabung ke posisi berkuota, dan respon undangan (FR-21 s.d FR-25). |

**Mata Kuliah:** Pemrograman Aplikasi Mobile (PAM)  
**Program Studi:** Sistem Informasi / Teknologi Informasi  
**Universitas:** Universitas Andalas  
**Versi Sistem:** 1.1.0

---

## 📋 Requirements

Untuk menjalankan project, pastikan telah tersedia:

- Flutter SDK
- Dart SDK
- Android Studio atau IDE yang mendukung Flutter
- Android Emulator atau perangkat Android
- Git

---

## 🚀 Cara Menjalankan Project

1. Clone repository & masuk ke folder project:
   ```bash
   git clone https://github.com/accfd/MyTeam.git
   cd MyTeam
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Konfigurasi Firebase untuk Push Notification (Android):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android
   ```
4. Jalankan aplikasi (wajib full restart/build setelah konfigurasi Firebase):
   ```bash
   flutter run
   ```
5. Analisis kode & jalankan seluruh automated test:
   ```bash
   flutter analyze
   flutter test
   ```

---

## 📌 Scope

### In Scope

- Pengelolaan akun dan data riwayat diri.
- Pengelolaan media sosial, minat, keahlian, dan pengalaman.
- Pembuatan dan pengelolaan tim.
- Pengelolaan kebutuhan anggota dan dokumen pendukung.
- Pencarian dan penyaringan tim.
- Pencarian calon anggota.
- Pengajuan bergabung dua arah.
- Penerimaan atau penolakan pengajuan.
- Pemantauan status pengajuan.
- Notifikasi terkait aktivitas pengajuan dan perubahan status.

### Out of Scope

MyTeam tidak mencakup:

- Katalog atau daftar resmi kegiatan.
- Pendaftaran resmi ke kegiatan.
- Pengelolaan tim setelah pembentukan selesai.
- Chat atau komunikasi langsung antarmahasiswa.
- Pembayaran atau transaksi.
- Sistem rekomendasi berbasis AI/ML.
- Admin sebagai aktor utama.
- Firebase Storage.

---

## 🔐 Catatan

MyTeam dirancang sebagai aplikasi **user-to-user** tanpa admin sebagai aktor utama. Data yang ditampilkan dalam aplikasi berasal dari data yang dimasukkan oleh pengguna.

Aplikasi membutuhkan koneksi internet untuk fungsi yang memerlukan pertukaran dan pembaruan data antarpengguna.

---

## 📄 Dokumentasi

Dokumentasi lengkap mengenai kebutuhan produk, functional requirements, non-functional requirements, user flow, data requirements, scope, dan constraints tersedia pada **Product Requirements Document (PRD)**.

---

## 📚 Academic Project

Project ini dikembangkan sebagai bagian dari **Mata Kuliah Mobile Programming, Fakultas Teknologi Informasi, Universitas Andalas**.
