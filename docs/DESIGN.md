# PANDUAN SISTEM DESAIN (DESIGN SYSTEM SPECIFICATION)
## APLIKASI MOBILE "MyTeam" — UNIVERSITAS ANDALAS

---

### Informasi Dokumen & Identitas Sistem Desain
| Metadata | Keterangan |
| :--- | :--- |
| **Nama Sistem Desain** | **MyTeam Claymorphism** |
| **Aplikasi Target** | MyTeam – Platform Kolaborasi dan Pembentukan Tim Mahasiswa Unand |
| **Fakultas / Kampus** | Teknologi Informasi, Universitas Andalas |
| **Dokumen Acuan** | Google Stitch Project (`Remix of MyTeam FIX`) |
| **Tipografi Utama** | Google Font: **Poppins** (`google_fonts`) |
| **Warna Utama Brand** | **Deep Navy** (`#10284E` / `#1E3A6E`) & **Gold** (`#D4A853`) |
| **Kanvas Latar** | **Mist** (`#EFF3F9` → `#E3E9F4`) |
| **Aset Gambar** | `assets/images/welcome_illustration.png`, `assets/images/default_poster.png`, `assets/images/logo-MyTeam.png` |

---

## 1. Filosofi & Karakter Visual (*Soft 3D Tactile Claymorphism*)

Sistem desain **MyTeam Claymorphism** mengusung karakter visual **3D Claymorphism** yang modern, lembut, taktil, dan akademis:
* **Puffy Tactile Cards:** Kartu putih (`#FFFFFF` → `#F8FAFD`) dengan sudut membulat besar (`28px`), batas putih tipis (`1.5px` `rgba(255, 255, 255, 0.92)`), serta bayangan lembut bernuansa navy (`rgba(16, 40, 78, 0.14)`).
* **Recessed Inset Fields:** Kolom input dan bilah segmen menggunakan cekungan lembut (`#EAEEF6` → `#E2E8F2`, radius `20px` atau `9999px`) agar terasa seperti permukaan tanah liat yang ditekan ke dalam.
* **Pill Actions & Floating Navigation:** Tombol aksi utama berbentuk kapsul penuh (`9999px`) dengan gradien Deep Navy (`#1E3A6E` → `#10284E`), dipadukan dengan bilah navigasi mengambang (*floating rounded white clay bottom navigation bar*).

---

## 2. Token Desain (*Design Tokens*)

### 2.1 Palet Warna
| Token | Hex | Kegunaan |
| :--- | :--- | :--- |
| `primary` | `#10284E` | Warna utama tombol, ikon aktif, dan heading penekanan |
| `primaryStart` | `#1E3A6E` | Titik awal gradien tombol navy 3D |
| `primaryContainer` | `#DCE6F7` | Latar chip status aktif & badge posisi |
| `secondary` | `#D4A853` | Aksen emas untuk badge IPK & jumlah pelamar/undangan |
| `secondaryContainer` | `#FFF3D6` | Banner informasi draf & rekomendasi minat |
| `tertiary` | `#2B6CB0` | Aksen biru sekunder & tautan teks |
| `tertiaryContainer` | `#DCEEFF` | Chip kategori kegiatan (Lomba/Riset/Proyek) & label keahlian |
| `error` | `#F28B82` | Border tombol Keluar & badge bahaya |
| `surface` | `#EFF3F9` | Latar kanvas utama bagian atas |
| `surfaceAlt` | `#E3E9F4` | Latar kanvas utama bagian bawah |
| `surfaceCard` | `#F8FAFD` | Warna kartu clay |
| `onSurface` | `#0F1D36` | Teks utama kontras tinggi |
| `onSurfaceVariant` | `#404959` | Teks deskripsi & label sekunder |
| `outline` | `#BAC4D4` | Border elemen sekunder & dropzone |
| `outlineVariant` | `#D6DFEC` | Divider tipis antar baris card |

### 2.2 Tipografi (`GoogleFonts.poppins`)
- **Display Large:** `34px` Bold (700)
- **Headline XL / LG / MD:** `24px` / `22px` / `18px` Bold (700)
- **Title MD:** `16px` SemiBold (600)
- **Body LG / MD / SM:** `15px` / `14px` / `12px` Regular (400)
- **Label LG / MD / SM:** `15px` (600) / `13px` (600) / `11px` (600)

### 2.3 Radius & Bentuk
- **Card Container:** `28px` (`1.75rem`)
- **Modal / Dialog Surface:** `28px–32px` (top sheet `36px`)
- **Input Field (`ClayInsetBox` / `ClayTextField`):** `20px`
- **Button, Chip, Segmented Control, Bottom Nav:** `9999px` (pill penuh)
