# Rencana Refactoring Arsitektur Aplikasi Mobile MyTeam

Dokumen ini menjadi panduan teknis tim pengembang **MyTeam** (Universitas Andalas) untuk melakukan migrasi dan *refactoring* basis kode Flutter agar selaras dengan materi perkuliahan **Pemrograman Aplikasi Mobile (PAM)** oleh **Husnil Kamil** ([materi_arsitektur_aplikasi_flutter.md](materi_arsitektur_aplikasi_flutter.md))—mencakup **Layered MVVM + Repository**, **Unidirectional Data Flow (UDF)**, **Single Source of Truth (SSOT)**, **Result & Command Pattern**, **Dependency Injection (`Provider`)**, serta **Automated Testing & Debugging**—dengan tetap menjaga isolasi kode antar PIC modul sesuai [PRD_MyTeam.md](PRD_MyTeam.md).

---

## 1. Landasan Arsitektur & Prinsip Utama

Mengacu pada materi perkuliahan (*Arsitektur Aplikasi Flutter*, *Data Pipeline*, *Local Storage*, *Async*, dan *Testing & Debugging*), sistem dibangun di atas pilar berikut:

1. **Layered MVVM + Repository (Tanpa Domain Layer):**
   * **UI Layer (`lib/ui/<fitur>/`):** Dikelompokkan **per fitur** agar setiap PIC memiliki ruang kerja terisolasi. Terdiri dari **View** (pasif & deklaratif, rasio 1:1 dengan ViewModel) dan **ViewModel** (`ChangeNotifier` yang mengubah data Repository menjadi *UI state* dan menyediakan `Command`).
   * **Data Layer (`lib/data/`):** Dikelompokkan **per tipe** (`model/`, `services/`, `repositories/`) karena data bersifat *cross-module* (lintas fitur), namun file di dalamnya dipecah per entitas agar meminimalkan konflik *merge*.
   * **Tanpa Domain Layer:** Penggabungan data lintas modul (seperti **Alur A–D**) dilakukan langsung di **ViewModel**.

2. **Aturan Ketergantungan & Aliran Data Satu Arah (UDF):**
   * `View` $\leftrightarrow$ `ViewModel` ($1:1$ via `ListenableBuilder`). `View` hanya boleh berisi logika tampilan, percabangan `if` sederhana, animasi, *layout*, dan *routing* sederhana.
   * `ViewModel` $\rightarrow$ `Repository` ($M:N$).
   * `Repository` $\rightarrow$ `Service` ($M:N$). `Repository` bertindak sebagai **SSOT**, melakukan *caching*, dan mentransformasi *raw data / ApiModel* menjadi model bersih.
   * `Service` bersifat **stateless** (jembatan eksternal ke REST API, `SharedPreferences`, *Local Notifications*, kamera/file picker).
   * **Larangan Keras:** Sesama `Repository` **tidak boleh** saling mengenal/mengimpor. `View` **tidak boleh** memanggil `Repository`, `Service`, maupun `SharedPreferences` secara langsung.

3. **Result & Command Pattern:**
   * Seluruh operasi asinkron pada `Service` dan `Repository` membungkus nilai kembalian ke dalam tipe `Result<T>` (`Ok<T>` atau `Error<T>`) untuk menghindari blok `try-catch` yang berantakan di UI.
   * Seluruh aksi pengguna pada `ViewModel` dibungkus dalam `Command0` / `Command1` sehingga siklus hidup *state* (**Idle $\rightarrow$ Running $\rightarrow$ Completed / Error**) dikelola otomatis tanpa variabel `bool isLoading` manual.

4. **Persistensi Lokal, Notifikasi OS, & HTTP Pipeline:**
   * Menggunakan `shared_preferences` (sudah terpasang di `pubspec.yaml`) melalui `LocalStorageService` dengan konstanta kunci terpusat (`storage_keys.dart`) untuk menyimpan token JWT, identitas user, draf tim lokal (`TeamDraftService`), dan riwayat ID notifikasi OS.
   * Menggunakan persistent `http.Client` terpusat pada `ApiClient` dengan validasi `statusCode == 200/201` sebelum `json.decode` dan deserialisasi via *factory constructor* `Model.fromJson()`.

---

## 2. Target Struktur Folder Proyek (`lib/`, `testing/`, & `test/`)

```text
MyTeam/
├── lib/
│   ├── main.dart                                   # Entry point & MultiProvider Dependency Injection
│   ├── config/
│   │   ├── app_config.dart                         # Base URL (Vercel/Local) & timeout constants
│   │   ├── api_endpoints.dart                      # Konstanta endpoint API v1
│   │   ├── app_constants.dart                      # Enumerasi kategori, status, & jenis notifikasi
│   │   └── storage_keys.dart                       # Konstanta key SharedPreferences (token, user_id, drafts, dll.)
│   ├── routing/
│   │   └── app_router.dart                         # Konfigurasi navigasi & injeksi ViewModel ke Screen
│   ├── utils/
│   │   ├── result.dart                             # Sealed class Result<T> (Ok / Error)
│   │   ├── command.dart                            # Command0 & Command1 untuk manajemen state async
│   │   ├── app_logger.dart                         # Wrapper dart:developer log() terbungkus kDebugMode
│   │   ├── date_formatter.dart                     # Utilitas format tanggal
│   │   └── validators.dart                         # Utilitas validasi form
│   │
│   ├── data/                                       # DATA LAYER (Dikelompokkan per Tipe, Dipisah per PIC)
│   │   ├── model/                                  # ApiModel / Immutable Models + factory fromJson() & toJson()
│   │   │   ├── user_model.dart                     # [Nayla / Fuadi] Model dasar akun & auth user
│   │   │   ├── profile_detail_model.dart           # [Fuadi] Modul 1 (data diri, skill, minat, pengalaman, medsos, tim diikuti)
│   │   │   ├── team_model.dart                     # [Nayla] Modul 2 (tim, kebutuhan posisi, dokumen, anggota, draf)
│   │   │   ├── application_model.dart              # [Rafa]  Modul 3 (feed tim, lamaran saya, pelamar masuk)
│   │   │   ├── invitation_model.dart               # [Diva]  Modul 4 (talent member, undangan masuk/terkirim)
│   │   │   └── notification_model.dart             # [Shared] Model notifikasi multi-modul (FR-07, FR-12, FR-20, FR-25)
│   │   │
│   │   ├── services/                               # Stateless External Bridge (HTTP, Storage, Platform)
│   │   │   ├── api_client.dart                     # [Shared] Persistent http.Client + header JWT + error parser
│   │   │   ├── local_storage_service.dart          # [Nayla / Fuadi] Wrapper SharedPreferences (sesi & preferensi)
│   │   │   ├── auth_service.dart                   # [Nayla / Fuadi] Endpoint /auth (login & register NIM)
│   │   │   ├── profile_service.dart                # [Fuadi]  Modul 1 (endpoint /profile & foto profil)
│   │   │   ├── team_service.dart                   # [Nayla]  Modul 2 (endpoint /teams & multipart dokumen)
│   │   │   ├── team_draft_service.dart             # [Nayla]  Modul 2 (persistensi multi-draf tim lokal)
│   │   │   ├── application_service.dart            # [Rafa]   Modul 3 (endpoint /teams/feed & /applications)
│   │   │   ├── talent_service.dart                 # [Diva]   Modul 4 (endpoint /members & invitations)
│   │   │   ├── notification_service.dart           # [Shared] Endpoint /notifications
│   │   │   └── local_notification_service.dart     # [Shared] Bridge flutter_local_notifications ke Notification Center HP
│   │   │
│   │   └── repositories/                           # Single Source of Truth (SSOT) + Interface & In-Memory Cache
│   │       ├── auth_repository.dart                # [Nayla / Fuadi] Interface + AuthRepositoryRemote
│   │       ├── profile_repository.dart             # [Fuadi] Interface + ProfileRepositoryRemote
│   │       ├── team_repository.dart                # [Nayla] Interface + TeamRepositoryRemote
│   │       ├── application_repository.dart         # [Rafa]  Interface + ApplicationRepositoryRemote
│   │       ├── talent_repository.dart              # [Diva]  Interface + TalentRepositoryRemote
│   │       └── notification_repository.dart        # [Shared] Interface + NotificationRepositoryRemote
│   │
│   └── ui/                                         # UI LAYER (Dikelompokkan per Fitur / PIC)
│       ├── core/                                   # Widget bersama & tema ("Academic Emerald Synergy")
│       │   ├── theme/
│       │   │   ├── app_colors.dart
│       │   │   ├── app_text_styles.dart
│       │   │   └── app_theme.dart
│       │   └── widgets/                            # MainHeaderAppBar, EmptyState, ErrorView, dll.
│       │
│       ├── auth/                                   # [Nayla / Fuadi] Splash, Login & Register (NIM & Kata Sandi)
│       │   ├── view_models/
│       │   │   └── auth_view_model.dart
│       │   └── widgets/
│       │       ├── splash_screen.dart
│       │       ├── login_screen.dart
│       │       └── register_screen.dart
│       │
│       ├── profile/                                # [Fuadi] Modul 1 (Data Riwayat Diri & Tim Diikuti)
│       │   ├── view_models/
│       │   │   └── profile_view_model.dart
│       │   └── widgets/
│       │       ├── profile_screen.dart
│       │       └── dialogs/                        # Edit data diri, keahlian, minat, pengalaman, medsos
│       │
│       ├── team_management/                        # [Nayla] Modul 2 (Pembuatan & Pengelolaan Tim)
│       │   ├── utils/
│       │   │   └── media_permission_helper.dart    # Cek izin OS kamera/penyimpanan & picker PDF/galeri/kamera
│       │   ├── view_models/
│       │   │   ├── my_teams_view_model.dart
│       │   │   └── team_form_view_model.dart
│       │   └── widgets/
│       │       ├── team_management_screen.dart     # Daftar tim + filter peran (Semua / Dibuat / Diikuti)
│       │       ├── team_management_create_screen.dart
│       │       ├── team_management_detail_screen.dart
│       │       └── team_management_edit_modal.dart
│       │
│       ├── team_feed/                              # [Rafa] Modul 3 (Pencarian Tim & Pengajuan Bergabung)
│       │   ├── view_models/
│       │   │   ├── team_feed_view_model.dart
│       │   │   └── applicant_review_view_model.dart
│       │   └── widgets/
│       │       ├── home_feed_screen.dart
│       │       ├── team_feed_detail_screen.dart
│       │       ├── team_applications_screen.dart
│       │       ├── application_detail_screen.dart
│       │       └── my_applications_screen.dart
│       │
│       ├── talent_search/                          # [Diva] Modul 4 (Pencarian & Pengajuan Anggota)
│       │   ├── view_models/
│       │   │   ├── talent_search_view_model.dart
│       │   │   └── invitation_view_model.dart
│       │   └── widgets/
│       │       ├── talent_search_screen.dart
│       │       ├── member_detail_screen.dart
│       │       └── received_invitations_screen.dart
│       │
│       ├── status/                                 # [Shared / Rafa & Diva] Tab Status Hub (Lamaran Saya & Undangan Masuk)
│       │   ├── view_models/
│       │   │   └── status_view_model.dart
│       │   └── widgets/
│       │       └── status_hub_screen.dart
│       │
│       └── notifications/                          # [Shared] Pusat Notifikasi Multi-Modul (FR-07, FR-12, FR-20, FR-25)
│           ├── view_models/
│           │   └── notification_view_model.dart
│           └── widgets/
│               └── notifications_modal.dart
│
├── testing/                                        # Fakes & Mocks untuk Pengujian Terisolasi
│   └── fakes/
│       ├── fake_auth_repository.dart               # [Nayla / Fuadi]
│       ├── fake_profile_repository.dart            # [Fuadi]
│       ├── fake_team_repository.dart               # [Nayla]
│       ├── fake_application_repository.dart        # [Rafa]
│       ├── fake_talent_repository.dart             # [Diva]
│       └── fake_notification_repository.dart       # [Shared]
│
└── test/                                           # Piramida Pengujian (Unit & Widget Test)
    ├── unit/
    │   ├── auth_view_model_test.dart               # [Nayla / Fuadi]
    │   ├── team_form_view_model_test.dart          # [Nayla]
    │   ├── profile_view_model_test.dart            # [Fuadi]
    │   ├── team_feed_view_model_test.dart          # [Rafa]
    │   ├── talent_search_view_model_test.dart      # [Diva]
    │   └── invitation_message_validator_test.dart  # [Diva] (migrasi dari test/features/talent_search/)
    └── widget/
        ├── login_screen_test.dart                  # [Nayla / Fuadi]
        ├── create_team_screen_test.dart            # [Nayla]
        ├── profile_screen_test.dart                # [Fuadi]
        ├── team_feed_screen_test.dart              # [Rafa]
        └── talent_search_screen_test.dart          # [Diva]
```

---

## 3. Tahapan Eksekusi Refactoring (5 Fase)

### Fase 1: Pondasi Core, Utilities, & Dependency Injection
**Target:** Menyediakan infrastruktur bersama sebelum migrasi fitur agar seluruh anggota tim memakai standar yang seragam.
* [ ] Tambahkan dependensi `provider` pada `pubspec.yaml` (`shared_preferences`, `permission_handler`, dan `flutter_local_notifications` sudah terpasang), lalu jalankan `flutter pub get`.
* [ ] Buat `lib/utils/result.dart` untuk pola `Result<T>` (`Ok` & `Error`) dan `lib/utils/command.dart` untuk `Command0` & `Command1`.
* [ ] Buat `lib/utils/app_logger.dart` menggunakan `developer.log(..., name: 'myteam.<modul>')` yang dibungkus `if (kDebugMode)` untuk menggantikan `print()`/`debugPrint()`.
* [ ] Buat `lib/config/storage_keys.dart` berisi konstanta kunci penyimpanan lokal (misal: `kAuthTokenKey`, `kUserIdKey`, `kTeamDraftsKey`, `kShownNotifIdsKey`).
* [ ] Refactor `lib/data/services/api_client.dart` menggunakan *persistent* `http.Client` yang menyisipkan header `Authorization: Bearer <token>` secara otomatis, memvalidasi kode status HTTP sebelum `json.decode`, dan mengembalikan `Result<T>`.

### Fase 2: Migrasi Data Layer (Models, Services, & Repositories)
**Target:** Memindahkan seluruh logika jaringan, serialisasi JSON, dan penyimpanan lokal keluar dari folder fitur ke `lib/data/`.
* [ ] **Model (`lib/data/models/`):** Pastikan seluruh properti bersifat `final` (*immutable*) dan memiliki `factory Model.fromJson(Map<String, dynamic> json)` yang aman terhadap nilai `null` (operator `??`).
* [ ] **Service (`lib/data/services/`):**
  * Pastikan semua kelas Service bersifat **stateless** dan mengembalikan `Future<Result<...>>`.
  * **Nayla / Fuadi** mengimplementasikan `LocalStorageService` (`SharedPreferences.getInstance()`) bersama `AuthService` untuk menyimpan/menghapus token sesi saat login/logout (`prefs.remove(kAuthTokenKey)`—jangan gunakan `prefs.clear()` agar draf lokal dan preferensi lain tidak ikut terhapus).
  * **Nayla** memigrasikan `TeamService` (upload multipart dokumen & `deleted_dokumen_ids`) serta `TeamDraftService`.
* [ ] **Repository (`lib/data/repositories/`):**
  * Buat kontrak *interface* (`abstract interface class <Entitas>Repository`) dan implementasi remote (`<Entitas>RepositoryRemote`) sesuai contoh pada [materi perkuliahan](materi_arsitektur_aplikasi_flutter.md#L196-L221) agar mudah diganti dengan `Fake<Entitas>Repository` saat testing.
  * Implementasikan *caching* di memori (misal `List<TeamModel>? _cachedTeams;`) agar Repository bertindak sebagai **SSOT**, serta sediakan `invalidateCache()` atau pembaruan lokal saat mutasi data (misalnya saat pelamar diterima pada **Alur B** atau undangan diterima pada **Alur D**, `TeamRepository` menyegarkan kuota tim).
* [ ] Daftarkan seluruh `Service` dan `Repository` secara berantai di `MultiProvider` pada `lib/main.dart`.

### Fase 3: Refactoring UI Layer ke Pola MVVM + Command
**Target:** Membersihkan seluruh Widget dari pemanggilan HTTP, `SharedPreferences`, maupun logika bisnis.
* [ ] **ViewModel (`lib/ui/<fitur>/view_models/`):**
  * Turunkan dari `ChangeNotifier`.
  * Terima dependensi `Repository` melalui *constructor injection* (koordinasi lintas `Repository` dilakukan di sini, atau lewat `Use-Case` jika kompleks).
  * Bungkus seluruh operasi *fetch* dan *submit* ke dalam `Command0` atau `Command1`.
* [ ] **View (`lib/ui/<fitur>/widgets/`):**
  * Terima `ViewModel` melalui konstruktor (di-inject oleh `app_router.dart` menggunakan `context.read<...Repository>()`).
  * Gunakan `StatelessWidget` untuk layar tampilan/daftar; untuk layar formulir yang membutuhkan `TextEditingController`, `TabController`, atau `ScrollController`, gunakan `StatefulWidget` tipis **hanya** untuk mengelola `initState()`/`dispose()` controller tersebut.
  * Gunakan `ListenableBuilder` yang mendengarkan objek `Command` (misal: `listenable: viewModel.loadTeams`) untuk merender *loading* (`running`), error (`error`), atau daftar data.
  * **Anti-Pola yang Dihapus:** Hilangkan pemanggilan `TeamFeedService` / `ApiClient` / `Future` langsung dari dalam Widget (terutama pada `home_feed_screen.dart`, `team_feed_detail_screen.dart`, `team_applications_screen.dart`, dan `notifications_modal.dart`).
  * **Pembersihan Struktur Lama (Clean Cutover):** Setelah seluruh file di `lib/core/` dan `lib/features/` dipindahkan ke `lib/config/`, `lib/utils/`, `lib/data/`, `lib/routing/`, dan `lib/ui/`, hapus folder `lib/core/`, `lib/features/`, serta `lib/routes.dart` agar struktur `lib/` 100% bersih mengikuti slide arsitektur dosen.

### Fase 4: Audit Layout & Debugging Terstruktur
**Target:** Menghilangkan potensi *crash* tampilan dan *UI jank* sebelum pengujian otomatis.
* [ ] Audit seluruh penggunaan `ListView`/`GridView` di dalam `Column` (seperti pada layar *Feed Tim*, *Daftar Pelamar*, *Tim Saya*, dan *Talent Search*) dan pastikan dibungkus `Expanded` atau `Flexible` untuk mencegah `RenderBox was not laid out` (*Unbounded Height*).
* [ ] Aktifkan sementara `debugPaintSizeEnabled = true` pada `main.dart` saat pengembangan untuk memeriksa *overflow* atau batas *padding* antar kartu tim/kandidat.
* [ ] Pantau performa rendering melalui Flutter DevTools (*Network View* dan *Performance View*) untuk memastikan tidak ada pemanggilan API berulang saat *rebuild* atau saat polling notifikasi.

### Fase 5: Implementasi Piramida Pengujian (`testing/` & `test/`)
**Target:** Memenuhi standar kualitas perangkat lunak berbasis arsitektur berlapis.
* [ ] **Fakes (`testing/fakes/`):** Setiap PIC membuat kelas `Fake<Entitas>Repository implements <Entitas>Repository` yang mengembalikan data dummy lokal tanpa koneksi internet.
* [ ] **Unit Test (`test/unit/`):** Setiap PIC menulis minimal 2 skenario pengujian `ViewModel` (kondisi sukses memuat data dan kondisi gagal/error) menggunakan Fake Repository, serta memigrasikan test yang sudah ada (`module4_viewmodel_lifecycle_test.dart`, `invitation_message_validator_test.dart`).
* [ ] **Widget Test (`test/widget/`):** Setiap PIC menulis minimal 1 pengujian widget menggunakan `WidgetTester` (`pumpWidget`, `tap`, `enterText`, `find.text`, `findsOneWidget`) untuk memverifikasi interaksi form atau daftar pada modulnya.
* [ ] Jalankan verifikasi akhir melalui terminal:
  ```powershell
  flutter analyze
  flutter test --coverage
  ```

---

## 4. Matriks Pembagian Tugas & Alur Lintas Modul

| PIC | Cakupan Modul | File Data Layer (`lib/data/`) | Folder UI Layer (`lib/ui/`) | Koordinasi Lintas Repository (di ViewModel) |
| :--- | :--- | :--- | :--- | :--- |
| **Nayla / Fuadi** | **Autentikasi** *(Splash, Login, Register)* | `models/user_model.dart`<br>`services/local_storage_service.dart`<br>`services/auth_service.dart`<br>`repositories/auth_repository.dart` | `ui/auth/` | • `AuthViewModel` mengelola sesi via `AuthRepository` (`LocalStorageService` + `AuthService`). |
| **Fuadi Dhiyaulhaq** | **Modul 1** *(Pengelolaan Data Riwayat Diri / Profil, FR-01 s.d. FR-07)* | `models/profile_detail_model.dart`<br>`services/profile_service.dart`<br>`repositories/profile_repository.dart` | `ui/profile/` | • `ProfileViewModel` membaca `ProfileRepository` + `TeamRepository` untuk riwayat tim yang diikuti (FR-06). |
| **Nayla Puspita Sari** | **Modul 2** *(Pembuatan & Pengelolaan Tim, FR-08 s.d. FR-12)* | `models/team_model.dart`<br>`services/team_service.dart`<br>`services/team_draft_service.dart`<br>`repositories/team_repository.dart` | `ui/team_management/` | • `MyTeamsViewModel` & `TeamFormViewModel` memakai `TeamRepository` (daftar tim, filter peran, draf, upload dokumen).<br>• `ManageTeamDetailViewModel` membaca `TeamRepository` + `ApplicationRepository` untuk jumlah & daftar pelamar masuk (**Alur B**). |
| **Rafa Gian Atthari** | **Modul 3** *(Pencarian Tim & Pengajuan Bergabung, FR-13 s.d. FR-20)* | `models/application_model.dart`<br>`services/application_service.dart`<br>`repositories/application_repository.dart` | `ui/team_feed/`<br>`ui/status/` *(bersama Diva)* | • `TeamFeedViewModel` & `ApplicantReviewViewModel` menggabungkan `TeamRepository`, `ApplicationRepository`, dan `ProfileRepository` (**Alur A** & **Alur B**). |
| **Diva Ramadhani** | **Modul 4** *(Pencarian Anggota & Pengajuan Anggota, FR-21 s.d. FR-25)* | `models/invitation_model.dart`<br>`services/talent_service.dart`<br>`repositories/talent_repository.dart` | `ui/talent_search/`<br>`ui/status/` *(bersama Rafa)* | • `TalentSearchViewModel` & `InvitationViewModel` menggabungkan `TalentRepository` (`ProfileRepository`) dan `TeamRepository` untuk memilih tim pengundang (**Alur C** & **Alur D**). |
| **Shared (Lintas Modul)** | **Notifikasi & Core** *(FR-07, FR-12, FR-20, FR-25)* | `models/notification_model.dart`<br>`services/notification_service.dart`<br>`services/local_notification_service.dart`<br>`repositories/notification_repository.dart` | `ui/core/`<br>`ui/notifications/` | • `NotificationViewModel` mengelola inbox notifikasi + sinkronisasi ke Notification Center HP (`LocalNotificationService`). |
