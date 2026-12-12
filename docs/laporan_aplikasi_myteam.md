# Laporan Aplikasi — MyTeam

**MyTeam** adalah aplikasi mobile Android untuk pencarian dan pembentukan tim bagi mahasiswa aktif **Universitas Andalas** dalam mengikuti lomba, penelitian, proyek, maupun kegiatan kolaboratif lainnya.

---

## 1. Deskripsi Aplikasi

### 1.1 Permasalahan yang Diselesaikan
Mahasiswa Universitas Andalas yang ingin berpartisipasi dalam kegiatan berbasis tim (lomba, riset, atau proyek) menghadapi beberapa kendala utama:
1. **Informasi Terfragmentasi:** Informasi pencarian anggota tim maupun pencari tim tersebar di banyak grup chat dan media sosial sehingga cepat tenggelam dan tidak terstruktur.
2. **Jangkauan Kolaborasi Terbatas:** Mahasiswa cenderung hanya mencari rekan dari lingkungan kelas atau organisasi yang sama, sehingga talenta lintas jurusan/fakultas sulit dipertemukan.
3. **Minimnya Informasi Kompetensi:** Tidak ada profil terstandar yang menampilkan keahlian, minat, pengalaman, serta informasi akademik (program studi, fakultas, IPK) untuk menilai kecocokan calon rekan tim.
4. **Ketidakjelasan Status & Kuota Rekrutmen:** Pelamar sering tidak mendapat kepastian status pengajuan (*menunggu*, *diterima*, atau *ditolak*), sementara pembuat tim kesulitan memantau sisa kuota tiap posisi secara akurat.

### 1.2 Deskripsi Umum Aplikasi
**MyTeam** menyatukan proses pencarian tim dan pencarian anggota dalam satu aplikasi mobile Android terintegrasi yang melayani dua peran sekaligus bagi setiap mahasiswa:
* **Pencari Tim:** Menjelajahi feed tim terbuka, memfilter berdasarkan kategori kegiatan atau keahlian, meninjau detail tim/poster/panduan, mengajukan lamaran pada posisi yang tersedia, serta memantau status pengajuan.
* **Pencari Anggota (Pembuat Tim):** Membuat tim dengan rincian kebutuhan posisi & kuota, mengunggah poster dan buku panduan, mencari kandidat mahasiswa (*talent scouting*), mengirim undangan bergabung, serta menyeleksi pelamar masuk.

Selain fitur inti di atas, aplikasi ini juga menerapkan:
* **Autentikasi Khusus Mahasiswa UNAND:** Registrasi & login menggunakan NIM dan email `@student.unand.ac.id` dengan token JWT.
* **Notifikasi Push Real-Time & Interaktif (FCM):** Setiap lamaran, keputusan, undangan, dan pembaruan profil mengirim push notification otomatis antar-pengguna; khusus notifikasi lamaran masuk dan undangan masuk dilengkapi tombol **Terima / Tolak** serta kolom input catatan langsung dari panel notifikasi Android.
* **Mode Offline (Cache Data Terakhir):** Jika koneksi internet terputus, aplikasi tetap menampilkan data terakhir yang tersimpan di cache lokal disertai banner status offline.

---

### 1.3 List Fitur Aplikasi & Alur Utama

#### A. Modul 1 — Autentikasi & Pengelolaan Profil Mahasiswa (`FR-01` – `FR-08`)
* **Autentikasi Akun:** Login dan registrasi berbasis NIM / email `@student.unand.ac.id` dengan enkripsi password (`bcryptjs`) dan sesi JWT (`SharedPreferences`).
* **Data Diri & Akademik:** Pengelolaan deskripsi singkat, nomor kontak/WhatsApp, program studi, fakultas, dan IPK.
* **Foto Profil:** Unggah foto dari kamera atau galeri maupun pilihan avatar preset.
* **Portofolio Mahasiswa:** CRUD tautan media sosial/portofolio, minat bidang kegiatan, keahlian (*skill*), dan riwayat pengalaman (kegiatan, peran, tahun, deskripsi).
* **Riwayat Tim & Notifikasi Profil:** Menampilkan tim yang dibuat/diikuti beserta posisi, serta mengirim notifikasi otomatis saat data profil diperbarui.

#### B. Modul 2 — Pembuatan & Pengelolaan Tim (`FR-09` – `FR-13`)
* **Buat Tim 3 Langkah:** Pengisian info tim (nama tim, nama kegiatan, kategori kegiatan, deskripsi maks. 250 kata), kebutuhan posisi & kuota, serta unggahan dokumen pendukung.
* **Draf Lokal Tim:** Menyimpan pengisian form sementara ke penyimpanan lokal jika tim belum siap dipublikasikan.
* **Validasi Client & Server + Keamanan Upload:**
  * Nama tim (3–100 karakter), nama kegiatan (3–150 karakter), deskripsi (maks. 250 kata), dan jumlah kuota per posisi (1–50) divalidasi di Flutter maupun backend.
  * Dokumen unggahan diperiksa *magic bytes* biner (maks. 5 MB): **Poster** hanya menerima foto (`JPG`/`PNG`/`WEBP`) dari kamera/galeri; **Buku Panduan** hanya menerima file `PDF` atau foto dari kamera.
* **Kelola Tim & Seleksi Pelamar:** Melihat tab *Semua*, *Tim Saya Buat*, dan *Tim Diikuti*; mengubah atau menghapus tim (khusus pemilik; kategori dikunci setelah dibuat); serta menerima/menolak pelamar dengan pengecekan kuota otomatis.

#### C. Modul 3 — Pencarian Tim & Pengajuan Bergabung (`FR-14` – `FR-21`)
* **Feed Tim Terbuka:** Menampilkan daftar tim berstatus `terbuka` beserta pencarian kata kunci, filter kategori (`Lomba`, `Penelitian`, `Proyek`, `Lainnya`), dan filter keahlian.
* **Detail Tim Publik:** Menampilkan deskripsi tim, poster, buku panduan (dapat dibuka/unduh), daftar anggota aktif, dan rincian sisa kuota posisi.
* **Ajukan Bergabung:** Memilih posisi yang kuotanya masih tersedia dan mengirim pesan pengajuan.
* **Pemantauan Status Lamaran:** Melihat daftar pengajuan pribadi beserta status (*Menunggu*, *Diterima*, *Ditolak*).

#### D. Modul 4 — Pencarian Anggota & Undangan (`FR-22` – `FR-26`)
* **Talent Search:** Mencari kandidat mahasiswa berdasarkan nama, NIM, atau program studi, memfilter berdasarkan keahlian & minat, serta melihat jumlah pengalaman kandidat.
* **Detail Profil Kandidat:** Meninjau profil akademik dan portofolio kandidat sebelum mengundang.
* **Undang ke Tim:** Memilih tim milik sendiri dan posisi yang masih memiliki kuota, lalu mengirim pesan undangan.
* **Hub Status Undangan:** Memantau undangan terkirim dan undangan masuk; saat kandidat menerima undangan, sistem memeriksa kapasitas kuota secara atomik (otomatis ditolak bila kuota sudah penuh).

#### E. Fitur Lintas Modul — Push Notification Interaktif & Mode Offline
* **Pusat Notifikasi In-App:** Daftar notifikasi dengan status dibaca/belum dibaca, aksi *Tandai semua dibaca*, navigasi langsung ke layar terkait, dan tombol salin **Firebase Installation ID (FID)**.
* **FCM End-to-End Otomatis:** Backend mengirim push notification melalui **FCM HTTP v1 API** ke perangkat tujuan berdasarkan FID yang tersinkronisasi otomatis saat login/buka aplikasi dan dihapus saat logout.
* **Aksi Langsung di Notifikasi Android:** Pada notifikasi `pengajuan_masuk` dan `undangan_masuk`, penerima dapat langsung menekan **Terima** atau **Tolak** serta mengetikkan catatan tanpa membuka aplikasi.
* **Mode Offline Cache:** Seluruh request `GET` menyimpan respon terakhir ke `LocalCacheService` per akun; saat offline, data terakhir tetap tampil dengan banner *"Sedang offline • Menampilkan data terakhir"*.

#### F. Ringkasan 4 Alur Pengguna Utama (User Flow)
| Alur | Skenario | Rantai Navigasi |
| :---: | :--- | :--- |
| **Alur A** | Pencari tim melamar ke tim terbuka | `Beranda (Feed)` → `Cari / Filter` → `Detail Tim` → `Ajukan Bergabung` → `Tab Status` |
| **Alur B** | Pembuat tim menyeleksi pelamar | `Tim Saya` → `Detail Tim` → `Kelola Pengajuan` → `Profil Pelamar` → `Terima / Tolak` |
| **Alur C** | Pembuat tim mengundang kandidat | `Talenta` → `Filter Keahlian/Minat` → `Profil Kandidat` → `Kirim Undangan` → `Status Terkirim` |
| **Alur D** | Kandidat merespons undangan masuk | `Notifikasi / Tab Status` → `Undangan Masuk` → `Terima / Tolak` → `Terdaftar di Anggota Tim` |

---

### 1.4 Screenshot Terkait

> **Petunjuk Pengisian Screenshot:**  
> Silakan ambil tangkapan layar aplikasi dari perangkat uji (OPPO A5s / Android), simpan ke folder `docs/screenshots/`, lalu ganti bagian `[INPUT SCREENSHOT DI SINI]` dengan gambar markdown `![Keterangan](screenshots/nama_file.png)`.

1. **Halaman Autentikasi (Splash, Welcome, Login & Register)**  
   * `[INPUT SCREENSHOT DI SINI: Login & Register dengan NIM/Email UNAND]`
2. **Halaman Beranda (Feed Tim & Filter)**  
   * `[INPUT SCREENSHOT DI SINI: Daftar tim terbuka, pencarian, dan filter kategori]`
3. **Halaman Pencarian Talenta (Talent Search)**  
   * `[INPUT SCREENSHOT DI SINI: Daftar kandidat mahasiswa & filter keahlian/minat]`
4. **Halaman Kelola Tim (MyTeam) & Form Buat/Edit Tim**  
   * `[INPUT SCREENSHOT DI SINI: Tab Tim Saya / Tim Diikuti serta form 3 langkah + upload poster/PDF]`
5. **Halaman Detail Tim & Seleksi Pelamar**  
   * `[INPUT SCREENSHOT DI SINI: Detail tim, kuota posisi, poster, dan daftar pelamar Terima/Tolak]`
6. **Halaman Status Hub (Lamaran Saya & Undangan Masuk/Keluar)**  
   * `[INPUT SCREENSHOT DI SINI: Sub-tab Status Lamaran dan Undangan Masuk]`
7. **Halaman Profil Mahasiswa**  
   * `[INPUT SCREENSHOT DI SINI: Biodata akademik, keahlian, minat, pengalaman, dan tim diikuti]`
8. **Pusat Notifikasi & Notifikasi Interaktif Android**  
   * `[INPUT SCREENSHOT DI SINI: Modal Notifikasi dalam aplikasi & pop-up notifikasi Android dengan tombol Terima/Tolak]`

---

## 2. Tech Stack & Arsitektur Sistem

### 2.1 Arsitektur Aplikasi Mobile (Layered MVVM + Repository)
Struktur folder `lib/` mengadopsi kombinasi pengelompokan **per fitur (UI Layer)** dan **per tipe (Data Layer)**:
* `lib/ui/` — *Views (Widgets)* dan *ViewModels* (`ChangeNotifier` + `Command` pattern) per fitur (`auth`, `profile`, `team_management`, `team_feed`, `talent_search`, `status`, `notifications`, serta komponen bersama di `ui/core/`).
* `lib/data/` — *Repositories* (SSOT + in-memory cache), *Services* (HTTP API client, `FcmNotificationService`, `LocalStorageService`, `LocalCacheService`), dan *Models*.
* `lib/routing/` — Konfigurasi rute terpusat (`AppRouter`).
* `lib/config/` — Konfigurasi environment (`AppConfig`), endpoint API (`ApiEndpoints`), konstanta, dan key penyimpanan.
* `lib/utils/` — `Result<T>`, `Command`, `Validators`, `NetworkStatus`, dan `AppLogger`.
* `test/` & `testing/` — Unit test, widget test, serta `fakes/` untuk pengujian terisolasi tanpa jaringan.

### 2.2 Daftar Tech Stack Lengkap

| Komponen | Teknologi / Package | Versi / Detail | Fungsi Utama |
| :--- | :--- | :--- | :--- |
| **Framework Mobile** | Flutter & Dart SDK | Dart `^3.10.4` | Pengembangan aplikasi Android lintas modul dengan tema *Claymorphism*. |
| **State Management** | `provider` + MVVM | `^6.1.2` | Dependency injection service & repository serta pemisahan UI dan logika. |
| **HTTP Client** | `http`, `http_parser` | `^1.2.2`, `^4.0.2` | Komunikasi REST API dengan injeksi JWT Bearer Token dan upload multipart. |
| **Local Storage & Cache** | `shared_preferences` + File Cache | `^2.3.2` | Penyimpanan sesi JWT, draf tim, dan cache JSON terakhir untuk mode offline. |
| **Media & Izin Perangkat** | `image_picker`, `file_picker`, `permission_handler`, `url_launcher` | `^1.2.3`, `^8.1.2`, `^11.3.1`, `^6.3.2` | Pengambilan foto kamera/galeri, dokumen PDF, izin kamera/penyimpanan OS, dan tautan eksternal. |
| **Tipografi** | `google_fonts` | `^6.2.1` | Font *Inter* sesuai pedoman desain aplikasi. |
| **Push Notification (Flutter)** | `firebase_core`, `firebase_messaging` | `^5.2.0`, `^17.1.0` | Registrasi perangkat menggunakan **FID** (`register()` & `onRegistered`), penanganan pesan *foreground*, *background*, dan *terminated*. |
| **Notifikasi Interaktif (Native)** | Kotlin (`NotificationCompat`, `RemoteInput`, `BroadcastReceiver`) | `minSdk 24`, `compileSdk 36` | Menampilkan tombol **Terima/Tolak** + input catatan langsung di panel notifikasi Android dan mengirim `PATCH` ke backend tanpa membuka aplikasi. |
| **Backend Server** | Node.js + Express.js | `express ^4.21.2` | REST API terstruktur (`/api/v1/auth`, `/profile`, `/teams`, `/applications`, `/members`, `/notifications`). |
| **Keamanan & Upload Backend** | `jsonwebtoken`, `bcryptjs`, `multer`, `google-auth-library`, `cors`, `dotenv` | `multer ^2.4.0`, `google-auth-library ^11.3.1` | Autentikasi JWT, hashing password, validasi *magic bytes* file upload (maks. 5 MB), dan OAuth2 untuk mengirim FCM HTTP v1 API. |
| **Database** | MySQL / TiDB Cloud | `mysql2 ^3.12.0` | Penyimpanan relasional dengan transaksi ACID (`FOR UPDATE`) dan penyimpanan biner `LONGBLOB` untuk dokumen tim & foto profil. |
| **Cloud Deployment** | Vercel Serverless | `https://my-team-chi-jade.vercel.app/api/v1` | Hosting backend API dan penyajian file media dari database tanpa bergantung pada disk lokal server. |

### 2.3 Skema Basis Data Utama
Basis data relasional terdiri dari **14 tabel** yang saling terhubung:
* **Identitas & Profil:** `Pengguna`, `Data_Diri`, `Media_Sosial`, `Data_Minat`, `Data_Keahlian`, `Data_Pengalaman`.
* **Tim & Dokumen:** `Data_Tim`, `Kebutuhan_Anggota_Tim`, `Dokumen_Pendukung`, `Anggota_Tim`.
* **Rekrutmen & Notifikasi:** `Pengajuan_Bergabung_Tim`, `Pengajuan_Anggota`, `Notifikasi`, `Perangkat_Notifikasi` (penyimpanan pasangan `fid` dan `id_pengguna` untuk push notification otomatis).

---

## 3. Pembagian Tanggung Jawab Anggota Kelompok

| No. | Nama Anggota | NIM | Peran / PIC | Ruang Lingkup & Tanggung Jawab |
| :---: | :--- | :---: | :--- | :--- |
| 1 | **Fuadi Dhiyaulhaq** | `2411522001` | **PIC Modul 1** *(Profil, Autentikasi & Hosting Backend)* | • Mengembangkan fitur registrasi & login akun mahasiswa UNAND berbasis JWT.<br>• Mengembangkan pengelolaan Data Diri, Foto Profil, Media Sosial, Minat, Keahlian, dan Pengalaman (`FR-01` – `FR-08`).<br>• Menangani integrasi alur penerimaan undangan bergabung ke tim (**Alur D**) dan deployment backend Vercel + TiDB Cloud. |
| 2 | **Nayla Puspita Sari** | `2411521007` | **PIC Modul 2** *(Manajemen Tim, Upload Aman, Notifikasi Interaktif & Offline)* | • Mengembangkan fitur Buat Tim 3 langkah, Draf Lokal, Daftar Tim Saya/Diikuti, Edit Tim, dan Hapus Tim (`FR-09` – `FR-13`) serta alur seleksi pelamar (**Alur B**).<br>• Menerapkan validasi input client-server (maks. 250 kata deskripsi) dan keamanan upload file (*magic bytes* poster foto & panduan PDF/kamera).<br>• Mengimplementasikan Push Notification FCM (FID), notifikasi interaktif Android (`RemoteInput`), mode offline cache, dan dokumentasi rilis APK. |
| 3 | **Rafa Gian Atthari** | `2411522014` | **PIC Modul 3** *(Feed Tim & Pengajuan Bergabung)* | • Mengembangkan halaman Beranda / Feed Tim terbuka beserta pencarian kata kunci, filter kategori, dan filter keahlian (`FR-14` – `FR-16`).<br>• Mengembangkan alur pengajuan bergabung ke tim (**Alur A**), halaman pemantauan status lamaran pribadi, serta manajemen daftar pengajuan masuk pada tim (`FR-17` – `FR-21`). |
| 4 | **Diva Ramadhani** | `2411521017` | **PIC Modul 4** *(Pencarian Talenta & Undangan Anggota)* | • Mengembangkan fitur pencarian kandidat (*Talent Search*) berdasarkan nama, NIM, prodi, keahlian, dan minat (`FR-22` – `FR-23`).<br>• Mengembangkan alur pengiriman undangan bergabung ke tim (**Alur C**) beserta validasi kuota posisi otomatis dan pemantauan status undangan terkirim/diterima (`FR-24` – `FR-26`). |
