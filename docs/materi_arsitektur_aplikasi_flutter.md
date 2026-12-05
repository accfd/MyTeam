# Materi Perkuliahan: Arsitektur Aplikasi Flutter

**Dosen Pengampu:** Husnil Kamil  
**Program Studi:** Sistem Informasi · Universitas Andalas  
**Referensi Utama:** Panduan Arsitektur Resmi Flutter & Studi Kasus Aplikasi *Compass*

---

## 1. Capaian Pembelajaran

Setelah mempelajari materi ini, mahasiswa diharapkan mampu:
1. **Menjelaskan** prinsip *separation of concerns*, *single source of truth*, dan aliran data satu arah (*unidirectional data flow*).
2. **Membedakan** peran `View`, `ViewModel`, `Repository`, `Service`, dan `use-case` dalam arsitektur Flutter.
3. **Merancang** struktur lapisan (*layers*) dan folder untuk sebuah fitur aplikasi Flutter.
4. **Menerapkan** pola MVVM (*Model-View-ViewModel*) dengan `ChangeNotifier`, `Repository`, `Service`, `Command Pattern`, dan `Dependency Injection` dalam kode Dart.

---

## 2. Mengapa Arsitektur Dibutuhkan?

Aplikasi yang tumbuh tanpa arsitektur yang jelas akan sulit untuk diskalakan (*scalable*), diuji (*testable*), dan dipelihara (*maintainable*). Panduan resmi Flutter menawarkan pola yang dapat diterapkan pada sebagian besar aplikasi—anggap ini sebagai pedoman (*guideline*), bukan aturan kaku, sehingga dapat disesuaikan dengan kebutuhan kompleksitas aplikasi.

---

## 3. Prinsip Dasar Arsitektur Bersih

Terdapat enam konsep utama yang mendasari arsitektur aplikasi Flutter (dengan tiga pilar utama):

1. **Separation of Concerns (Pemisahan Tanggung Jawab):**
   * Prinsip terpenting: membagi aplikasi menjadi unit-unit mandiri.
   * Pisahkan logika UI dari logika bisnis/data, lalu pisahkan lagi per fitur. *UI Layer* hanya fokus pada tampilan, sedangkan *Data Layer* fokus pada logika dan manajemen data.
2. **Single Source of Truth / SSOT (Sumber Kebenaran Tunggal):**
   * Setiap jenis data hanya memiliki satu sumber kebenaran, biasanya dikelola secara terpusat oleh sebuah `Repository`. Hal ini mencegah duplikasi *state* dan inkonsistensi data.
3. **Unidirectional Data Flow (Aliran Data Satu Arah):**
   * *State* mengalir ke bawah (dari *Data Layer* ke *UI Layer*), sedangkan *event*/interaksi pengguna mengalir ke atas (dari *UI Layer* ke *Data Layer*).
4. **UI = $f(\text{state})$:**
   * Flutter bersifat deklaratif: UI selalu dibangun ulang (*rebuild*) untuk mencerminkan *state* terkini yang bersifat *immutable*.
5. **Extensibility:**
   * Setiap komponen memiliki *input* dan *output* yang jelas, sehingga implementasinya mudah diganti atau diperluas tanpa merusak komponen lain.
6. **Testability:**
   * `ViewModel` dapat diuji secara terisolasi dengan melakukan *mocking* atau menggunakan *fake* pada `Repository`, tanpa perlu merender widget Flutter.

---

## 4. Prinsip dan Lapisan (Layered MVVM Architecture)

Aplikasi dibagi menjadi dua lapisan utama (**UI Layer** dan **Data Layer**), dengan satu lapisan opsional di tengah (**Domain Layer**) untuk aplikasi dengan logika bisnis yang kompleks. Setiap lapisan hanya boleh berkomunikasi dengan lapisan tepat di atas atau di bawahnya.

```text
+-------------------------------------------------------+
|                       UI LAYER                        |
|   [ View (Widget) ]  <--- 1:1 --->  [ ViewModel ]     |
+-------------------------------------------------------+
                           |
                           v  (Opsional: Domain Layer / Use-Case)
+-------------------------------------------------------+
|                      DATA LAYER                       |
|   [ Repository ]  -------------->  [ Service ]        |
+-------------------------------------------------------+
```

### Komposisi Satu Fitur Aplikasi
* **1 View:** Mendeskripsikan tampilan antarmuka (UI).
* **1 ViewModel:** Menangani logika presentasi dan mengubah data menjadi *UI state*.
* **$\ge 1$ Repository:** Bertindak sebagai sumber kebenaran (*Single Source of Truth*) data aplikasi.
* **$\ge 0$ Service:** Berinteraksi dengan API eksternal, server, penyimpanan lokal, atau plugin platform.
* *(Opsional)* **Use-Case / Interactor:** Di *Domain Layer* untuk fitur yang sangat kompleks.

---

## 5. Membedah UI Layer (MVVM)

### A. View (Widget)
* Kelas widget dalam aplikasi (komposisi beberapa widget yang membentuk sebuah fitur, misalnya satu layar `Scaffold` beserta widget di bawahnya).
* **Bersifat deklaratif & pasif:** Tidak mengandung logika bisnis. Semua data diterima dari `ViewModel`, dan interaksi pengguna (*tap*, *swipe*, input teks) diteruskan ke `ViewModel`.
* **Logika yang diperbolehkan di dalam View:**
  * Percabangan `if` sederhana untuk menampilkan/menyembunyikan widget berdasarkan *flag* atau *field nullable* di `ViewModel`.
  * Logika animasi.
  * Logika tata letak (*layout*) berdasarkan ukuran atau orientasi layar.
  * Logika *routing* sederhana.

### B. ViewModel (UI State Manager)
* Berpasangan **1-ke-1** dengan `View` (mendefinisikan satu fitur, meski tidak selalu berupa layar penuh; contoh: `LoginView + LoginViewModel` berupa layar penuh, sedangkan `LogoutView + LogoutViewModel` cukup berupa satu tombol di menu).
* **Tanggung jawab utama:**
  1. **Transformasi data:** Mengambil data dari `Repository`, lalu memfilter, mengurutkan, atau menggabungkannya menjadi *UI state* yang siap ditampilkan.
  2. **Menjaga UI state:** Menyimpan *state* (seperti `isLoading`, visibilitas, posisi *carousel*) agar `View` dapat dibangun ulang tanpa kehilangan data.
  3. **Menyediakan Command:** Mengekspos *callback* (*Command Pattern*) untuk dieksekusi oleh *event handler* di `View` tanpa `View` perlu tahu detail implementasinya.

---

## 6. Membedah Data Layer

### A. Repository (Pusat Kebenaran / SSOT)
* Bertindak sebagai *Single Source of Truth* untuk tipe data tertentu (buat satu `Repository` untuk setiap jenis data).
* Mengambil data mentah (*ApiModel* / JSON) dari `Service` dan mengubahnya menjadi **Domain Model** yang bersih dan matang untuk dikonsumsi `ViewModel`.
* **Aturan Penting:** Sesama `Repository` **tidak boleh saling mengenal/mengimpor**. Jika perlu menggabungkan data dari dua `Repository`, lakukan di `ViewModel` atau di `Use-Case` (*Domain Layer*).
* **Logika bisnis yang berada di Repository:**
  * *Caching* data di memori atau lokal.
  * Penanganan *error* dan logika *retry*.
  * Memperbarui data akibat aksi pengguna atau *polling* ke `Service`.

### B. Service (Jembatan Eksternal)
* Lapisan paling bawah yang membungkus sumber data di luar kode Dart aplikasi (endpoint REST API, Firebase, database lokal, file sistem, atau API platform iOS/Android).
* **Karakteristik:** Kelas Dart yang **stateless** (tidak menyimpan *state* apa pun).
* Mengembalikan objek asinkron seperti `Future` atau `Stream` berisi data mentah (*raw data* / *ApiModel*).

---

## 7. Hubungan Antarkomponen & Aliran Data Satu Arah

### Matriks Hubungan Antarkomponen

| Hubungan | Kardinalitas | Menyimpan State? | Keterangan |
| :--- | :--- | :--- | :--- |
| **View & ViewModel** | Satu ke satu ($1:1$) | View: Tidak Ada | Satu `ViewModel` untuk satu `View` (kumpulan widget). `View` hanya tahu `ViewModel`. |
| **ViewModel & Repository** | Banyak ke banyak ($M:N$) | ViewModel: Ya (*UI State*) | `ViewModel` dapat memakai beberapa `Repository`; satu `Repository` dapat dipakai banyak `ViewModel`. |
| **Repository & Service** | Banyak ke banyak ($M:N$) | Repository: Ya (*App-wide*) | `Repository` memakai satu/lebih `Service`; satu `Service` dapat dipakai beberapa `Repository`. |
| **Repository & Repository** | Tidak ada ($0$) | — | Tidak boleh saling mengenal; gabungkan data di `ViewModel` atau `Use-Case`. |
| **Service** | — | Tidak Ada | *Stateless*, tidak mengetahui keberadaan lapisan di atasnya. |

### Siklus Aliran Data Satu Arah (*Unidirectional Data Flow*)
1. **User Tap:** Pengguna menekan tombol di `View`; *event handler* memanggil *method*/*Command* di `ViewModel`.
2. **Command.execute():** `ViewModel` menjalankan perintah dan meneruskan permintaan perubahan data ke `Repository`.
3. **Fetch API:** `Repository` memanggil `Service` untuk mengambil atau memperbarui data eksternal.
4. **State Change:** `Repository` mengembalikan data baru ke `ViewModel`, lalu `ViewModel` memperbarui *UI state*.
5. **notifyListeners():** `ViewModel` memberi tahu `View` bahwa *state* telah berubah.
6. **UI Rebuild:** `View` memanggil ulang metode `build()` untuk merender tampilan sesuai *state* terbaru.

---

## 8. Domain Layer (Opsional)

*Domain layer* berisi **Use-Case** (atau *interactor*) yang membungkus logika bisnis apabila logika tersebut:
* Menggabungkan data dari beberapa `Repository`,
* Sangat kompleks, atau
* Dipakai ulang (*reusable*) oleh beberapa `ViewModel`.

> *"Hasilnya bukan lasagna berlapis, melainkan hidangan dengan dua menu utama (UI layer dan data layer) dan satu lauk pendamping (domain layer)."*

| Kelebihan Menggunakan Use-Case | Kekurangan Menggunakan Use-Case |
| :--- | :--- |
| Menghindari duplikasi kode di berbagai `ViewModel`. | Menambah kompleksitas arsitektur (lebih banyak kelas dan beban kognitif). |
| *Testability* meningkat karena logika bisnis terpisah dari *UI state*. | Pengujian membutuhkan *mock* tambahan. |
| Kode `ViewModel` menjadi lebih ringkas dan mudah dibaca. | Menambah kode *boilerplate*. |

---

## 9. Struktur Folder Proyek (Studi Kasus: Compass App)

Mengombinasikan dua pendekatan pengelompokan: **per fitur** pada *UI Layer* dan **per tipe** pada *Data Layer*.

```text
lib/
├── ui/
│   ├── core/                  # Widget bersama (reusable) dan tema aplikasi
│   └── <fitur>/               # Dikelompokkan PER FITUR
│       ├── view_models/       # <fitur>_view_model.dart
│       └── widgets/           # <fitur>_screen.dart & sub-widget fitur
├── domain/                    # (Opsional)
│   ├── models/                # Domain models bersih
│   └── use_cases/             # Use-case lintas repository
├── data/                      # Dikelompokkan PER TIPE
│   ├── repositories/          # Implementasi Repository (SSOT)
│   ├── services/              # API Client & Platform Services
│   └── model/                 # ApiModel (struktur JSON / database mentah)
├── config/                    # Konfigurasi environment & konstanta
├── routing/                   # Konfigurasi navigasi (misal: GoRouter)
├── utils/                     # Utilitas (Result<T>, Command, Logger)
└── main.dart                  # Entry point & Dependency Injection

test/                          # Unit test & Widget test
testing/                       # Fakes dan Mocks untuk pengujian
```

---

## 10. Implementasi Kode & Pola Desain Utama

### 1. Service Class & `Result<T>` Pattern
Pola nilai kembalian `Result<T>` membungkus hasil operasi asinkron (`Ok` atau `Error`) sehingga lapisan di atasnya tidak dipenuhi blok `try-catch` yang berantakan.

```dart
class ApiClient {
  // Mengambil raw data dari server (API Model)
  Future<Result<List<DestinationApiModel>>> getDestinations() async {
    // HTTP GET call logic...
  }

  // Mengembalikan objek Result asinkron
  Future<Result<BookingApiModel>> postBooking(BookingApiModel booking) async {
    // HTTP POST call logic...
  }
}
```

### 2. Repository Class (Transformasi & Caching)
`Repository` menerima `Service` melalui *constructor* (Dependency Injection), melakukan *caching*, dan merakit *raw data* menjadi *Domain Model*.

```dart
class BookingRepositoryRemote implements BookingRepository {
  BookingRepositoryRemote({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<Result<Booking>> getBooking(int id) async {
    final result = await _apiClient.getBooking(id);
    if (result is Error<BookingApiModel>) {
      return Result.error(result.error);
    }
    final rawData = result.asOk.value;

    // Transformasi dari ApiModel ke Domain Model
    return Result.ok(
      Booking(
        startDate: rawData.startDate,
        destination: await _apiClient.getDestination(rawData.destinationRef),
      ),
    );
  }
}
```

### 3. Command Pattern pada ViewModel
`Command0` (tanpa argumen) dan `Command1` (1 argumen) membungkus metode asinkron (`Future`) serta secara otomatis mengelola siklus hidup *state* (**Idle $\rightarrow$ Running $\rightarrow$ Completed / Error**) dan memanggil `notifyListeners()`, sehingga menghapus kebutuhan variabel `bool isLoading` yang repetitif.

```dart
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository {
    // Inisialisasi Command di Constructor
    load = Command0(_load)..execute();
    deleteBooking = Command1(_deleteBooking);
  }

  final BookingRepository _bookingRepository;

  // Objek Command yang dipantau oleh View
  late Command0 load;
  late Command1<void, int> deleteBooking;

  List<BookingSummary> _bookings = [];
  List<BookingSummary> get bookings => _bookings;

  Future<Result<void>> _load() async {
    final result = await _bookingRepository.getBookingsList();
    if (result is Ok<List<BookingSummary>>) {
      _bookings = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<void>> _deleteBooking(int id) async {
    // Logika menghapus data via Repository...
  }
}
```

### 4. View Mendengarkan State via `ListenableBuilder`
`View` menggunakan `ListenableBuilder` untuk memantau perubahan pada `Command` atau `ViewModel` secara spesifik.

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});
  final HomeViewModel viewModel; // Di-inject via Router/Provider

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel.load, // Mendengarkan Command secara spesifik
      builder: (context, _) {
        // Bereaksi terhadap state Command
        if (viewModel.load.running) {
          return const Center(child: CircularProgressIndicator());
        }
        if (viewModel.load.error) {
          return const Center(child: Text('Terjadi kesalahan memuat data'));
        }

        return ListView.builder(
          itemCount: viewModel.bookings.length,
          itemBuilder: (_, index) => BookingCard(
            booking: viewModel.bookings[index],
            // Eksekusi Command saat terjadi interaksi pengguna
            onDismissed: () => viewModel.deleteBooking.execute(
              viewModel.bookings[index].id,
            ),
          ),
        );
      },
    );
  }
}
```

### 5. Dependency Injection (DI) dengan `Provider`
DI memisahkan proses pembuatan objek dari penggunaannya. Komponen disuntikkan secara berantai dari lapisan terbawah (`Service` $\rightarrow$ `Repository` $\rightarrow$ `ViewModel` $\rightarrow$ `View`) menggunakan `MultiProvider`.

```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        // 1. Daftarkan Service (paling independen, diinstansiasi pertama)
        Provider(create: (context) => ApiClient()),

        // 2. Daftarkan Repository dengan menyuntikkan Service dari pohon Provider
        ChangeNotifierProvider(
          create: (context) => BookingRepositoryRemote(
            apiClient: context.read<ApiClient>(),
          ) as BookingRepository,
        ),

        // 3. ViewModel biasanya di-inject pada level Router (misal: GoRouter)
        // dengan memanggil context.read<BookingRepository>()
      ],
      child: const MainApp(),
    ),
  );
}
```

---

## 11. Ringkasan Aturan Best Practice

* ✅ **Pisahkan lapisan:** Bagi aplikasi menjadi *UI Layer* dan *Data Layer*, lalu pisahkan lagi berdasarkan tanggung jawab (*per fitur* di UI, *per tipe* di Data).
* ✅ **View pasif:** Tanpa logika bisnis; hanya berisi logika tampilan, animasi, *layout*, dan *routing* sederhana.
* ✅ **1 View : 1 ViewModel:** Seluruh logika presentasi dan transformasi data UI berada di `ViewModel`.
* ✅ **Repository sebagai SSOT:** Satu `Repository` untuk setiap jenis data; bertanggung jawab atas *caching* dan konversi ke *Domain Model*.
* ✅ **Service stateless:** Satu kelas untuk setiap sumber data eksternal, tanpa menyimpan *state*.
* ✅ **Isolasi antar-Repository:** Sesama `Repository` tidak boleh saling mengenal; gabungkan data lintas entitas di `ViewModel` atau `Use-Case`.
* ✅ **Aliran data satu arah:** Perubahan data hanya terjadi di *Data Layer*, dan *state* mengalir turun secara reaktif ke *UI Layer*.
* ✅ **Gunakan Domain Layer seperlunya:** Tambahkan *Use-Case* hanya ketika logika bisnis sangat kompleks atau dipakai berulang oleh banyak `ViewModel`.