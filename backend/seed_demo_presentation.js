/**
 * Seeder idempotent untuk membersihkan sisa data uji coba dan mengisi data
 * demo presentasi video aplikasi MyTeam (4 Alur Utama + Profil Lengkap).
 *
 * Cara pakai (dari folder backend/):
 *   node seed_demo_presentation.js
 *
 * Aman dijalankan ulang berkali-kali untuk mereset state demo sebelum retake video.
 * CATATAN: Tidak menghapus tabel `Perangkat_Notifikasi` (token FCM HP tetap aman)
 * dan tidak menimpa foto profil / password akun utama yang sudah ada.
 */

const bcrypt = require('bcryptjs');
const db = require('./src/config/db');

// Sesuaikan bila akun demo di 2 HP berbeda:
const OWNER_DEMO_ID = 'usr_fuadi_01';     // Akun 1 (Ketua Tim Demo)
const CANDIDATE_DEMO_ID = 'usr_nayla_04'; // Akun 2 (Pelamar / Kandidat Demo)

const EXTRA_PROFILE_ENRICHMENT = [
  {
    id_pengguna: 'usr_diva_03',
    defaultAvatar: 'assets/images/avatar_female.jpg',
    pengalaman: [
      {
        id: 'exp_demo_diva_1',
        nama_kegiatan: 'UI/UX Competition COMPFEST 17',
        peran: 'Lead Product Designer',
        tahun: 2025,
        deskripsi_pengalaman: 'Merancang prototipe aplikasi layanan aksesibilitas kampus dan meraih posisi Finalis Nasional.',
      },
      {
        id: 'exp_demo_diva_2',
        nama_kegiatan: 'Workshop Design System FTI Unand',
        peran: 'Pemateri Figma',
        tahun: 2026,
        deskripsi_pengalaman: 'Membimbing 60+ mahasiswa dalam menyusun komponen UI reusable dan token desain.',
      },
    ],
  },
  {
    id_pengguna: 'usr_1792517065153', // Ferdian Rahman
    defaultAvatar: 'assets/images/avatar_male.jpg',
    dataDiri: {
      deskripsi_singkat: 'Mahasiswa Sistem Informasi yang tertarik pada UI/UX Research, perancangan antarmuka web, dan manajemen proyek digital.',
      kontak: '081270001004',
      program_studi: 'Sistem Informasi',
      fakultas: 'Teknologi Informasi',
      ipk: 3.74,
    },
    medsos: [
      { id: 'soc_demo_ferd_1', nama: 'LinkedIn', link: 'https://linkedin.com/in/ferdian-rahman' },
      { id: 'soc_demo_ferd_2', nama: 'Behance', link: 'https://behance.net/ferdianrahman' },
    ],
    minat: [
      { id: 'mnt_demo_ferd_1', minat: 'UI/UX Design', deskripsi: 'Perancangan pengalaman pengguna yang intuitif untuk aplikasi layanan publik dan kampus.' },
      { id: 'mnt_demo_ferd_2', minat: 'Product Management', deskripsi: 'Penyusunan roadmap produk, user story, dan evaluasi fitur aplikasi.' },
    ],
    keahlian: [
      { id: 'khl_demo_ferd_1', keahlian: 'Figma & Wireframing', deskripsi: 'Pembuatan wireframe, interactive prototype, dan user flow terstruktur.' },
      { id: 'khl_demo_ferd_2', keahlian: 'System Analysis', deskripsi: 'Pemodelan kebutuhan sistem dengan UML, Use Case, dan BPMN.' },
    ],
    pengalaman: [
      {
        id: 'exp_demo_ferd_1',
        nama_kegiatan: 'Lomba Inovasi Digital Mahasiswa (LIDM) 2025',
        peran: 'UI/UX Designer',
        tahun: 2025,
        deskripsi_pengalaman: 'Mendesain media pembelajaran interaktif berbasis mobile untuk siswa SMA.',
      },
    ],
  },
  {
    id_pengguna: 'usr_1792519006457', // Farrel Ghufran Rahman
    defaultAvatar: 'assets/images/avatar_male.jpg',
    dataDiri: {
      deskripsi_singkat: 'Product & UI/UX Designer dengan ketertarikan pada desain aplikasi mobile Claymorphism serta riset usability.',
      kontak: '081270001009',
      program_studi: 'Sistem Informasi',
      fakultas: 'Teknologi Informasi',
      ipk: 3.81,
    },
    medsos: [
      { id: 'soc_demo_far_1', nama: 'LinkedIn', link: 'https://linkedin.com/in/farrel-ghufran' },
      { id: 'soc_demo_far_2', nama: 'GitHub', link: 'https://github.com/farrelghufran' },
    ],
    minat: [
      { id: 'mnt_demo_far_1', minat: 'UI/UX Design', deskripsi: 'Eksplorasi desain antarmuka modern dan pengujian kegunaan pada aplikasi mobile.' },
      { id: 'mnt_demo_far_2', minat: 'Software Engineering', deskripsi: 'Pengembangan frontend responsif dan kolaborasi lintas disiplin.' },
    ],
    keahlian: [
      { id: 'khl_demo_far_1', keahlian: 'Figma & Design System', deskripsi: 'Menyusun auto-layout, style guide, dan prototipe interaktif di Figma.' },
      { id: 'khl_demo_far_2', keahlian: 'Flutter UI', deskripsi: 'Mengonversi desain Figma menjadi widget Flutter yang presisi dan responsif.' },
    ],
    pengalaman: [
      {
        id: 'exp_demo_far_1',
        nama_kegiatan: 'GEMASTIK XVII Divisi Desain Pengalaman Pengguna',
        peran: 'UX Researcher & Designer',
        tahun: 2025,
        deskripsi_pengalaman: 'Melakukan wawancara pengguna dan merancang alur aplikasi pendamping UMKM lokal.',
      },
    ],
  },
  {
    id_pengguna: 'usr_1796886893557', // Zilfa Julyafitri
    defaultAvatar: 'assets/images/avatar_female.jpg',
    dataDiri: {
      deskripsi_singkat: 'Fullstack Web & Backend Developer yang berfokus pada Node.js, REST API, serta perancangan skema basis data relasional.',
      kontak: '081270001013',
      program_studi: 'Sistem Informasi',
      fakultas: 'Teknologi Informasi',
      ipk: 3.89,
    },
    medsos: [
      { id: 'soc_demo_zil_1', nama: 'GitHub', link: 'https://github.com/zilfajulyafitri' },
      { id: 'soc_demo_zil_2', nama: 'LinkedIn', link: 'https://linkedin.com/in/zilfa-julyafitri' },
    ],
    minat: [
      { id: 'mnt_demo_zil_1', minat: 'Backend & Cloud Architecture', deskripsi: 'Membangun layanan API scalable menggunakan Express.js dan MySQL/TiDB Cloud.' },
      { id: 'mnt_demo_zil_2', minat: 'Smart City Solutions', deskripsi: 'Integrasi data geospasial untuk solusi mobilitas perkotaan.' },
    ],
    keahlian: [
      { id: 'khl_demo_zil_1', keahlian: 'Node.js & Express', deskripsi: 'Pengembangan RESTful API, autentikasi JWT, dan optimasi query SQL.' },
      { id: 'khl_demo_zil_2', keahlian: 'React & Tailwind', deskripsi: 'Pembangunan dashboard web admin dan visualisasi data real-time.' },
    ],
    pengalaman: [
      {
        id: 'exp_demo_zil_1',
        nama_kegiatan: 'Hackathon Smart City Sumatera Barat 2025',
        peran: 'Backend Lead',
        tahun: 2025,
        deskripsi_pengalaman: 'Mengembangkan API rute angkutan ramah lingkungan dan integrasi webhook real-time.',
      },
    ],
  },
  {
    id_pengguna: 'usr_1797121912659', // Hanindya Humaira
    defaultAvatar: 'assets/images/avatar_female.jpg',
    dataDiri: {
      deskripsi_singkat: 'Mahasiswa Teknologi Informasi yang fokus pada Machine Learning, Computer Vision, dan pengolahan dataset ilmiah.',
      kontak: '081270001018',
      program_studi: 'Sistem Informasi',
      fakultas: 'Teknologi Informasi',
      ipk: 3.91,
    },
    medsos: [
      { id: 'soc_demo_han_1', nama: 'GitHub', link: 'https://github.com/hanindyahumaira' },
      { id: 'soc_demo_han_2', nama: 'LinkedIn', link: 'https://linkedin.com/in/hanindya-humaira' },
    ],
    minat: [
      { id: 'mnt_demo_han_1', minat: 'Artificial Intelligence', deskripsi: 'Penerapan deep learning dan computer vision untuk sektor kesehatan dan pangan.' },
    ],
    keahlian: [
      { id: 'khl_demo_han_1', keahlian: 'Python & PyTorch', deskripsi: 'Pelatihan model klasifikasi citra dan evaluasi metrik akurasi.' },
      { id: 'khl_demo_han_2', keahlian: 'Data Science', deskripsi: 'Eksplorasi data, pembersihan fitur, dan visualisasi insight.' },
    ],
    pengalaman: [
      {
        id: 'exp_demo_han_1',
        nama_kegiatan: 'Asisten Praktikum Dasar Pemrograman Python',
        peran: 'Asisten Laboratorium',
        tahun: 2026,
        deskripsi_pengalaman: 'Mendampingi mahasiswa baru dalam memahami struktur data dan algoritma dasar.',
      },
    ],
  },
  {
    id_pengguna: 'usr_1797146394857', // Lyvia Putri Lestari
    defaultAvatar: 'assets/images/avatar_female.jpg',
    dataDiri: {
      deskripsi_singkat: 'Quality Assurance & Technical Writer yang teliti dalam pengujian fungsional, dokumentasi PRD, dan koordinasi publikasi tim.',
      kontak: '081270001006',
      program_studi: 'Sistem Informasi',
      fakultas: 'Teknologi Informasi',
      ipk: 3.86,
    },
    medsos: [
      { id: 'soc_demo_lyv_1', nama: 'LinkedIn', link: 'https://linkedin.com/in/lyvia-putri' },
    ],
    minat: [
      { id: 'mnt_demo_lyv_1', minat: 'Software Quality Assurance', deskripsi: 'Pengujian skenario end-to-end, penulisan test case, dan validasi pengalaman pengguna.' },
      { id: 'mnt_demo_lyv_2', minat: 'Riset Ilmiah & PKM', deskripsi: 'Penyusunan karya tulis ilmiah serta proposal pendanaan kompetitif.' },
    ],
    keahlian: [
      { id: 'khl_demo_lyv_1', keahlian: 'QA & Usability Testing', deskripsi: 'Black-box testing, bug reporting terstruktur, dan uji aksesibilitas.' },
      { id: 'khl_demo_lyv_2', keahlian: 'Scientific Writing', deskripsi: 'Penulisan dokumen teknis, abstrak ilmiah, dan tata naskah PKM.' },
    ],
    pengalaman: [
      {
        id: 'exp_demo_lyv_1',
        nama_kegiatan: 'Program Kreativitas Mahasiswa (PKM-PM) 2025',
        peran: 'Penulis & Koordinator Lapangan',
        tahun: 2025,
        deskripsi_pengalaman: 'Menyusun proposal pendampingan literasi digital dan mengelola jadwal luaran kegiatan.',
      },
    ],
  },
];

const TEAMS = [
  {
    id_tim: 'tim_demo_01',
    id_pengguna: OWNER_DEMO_ID,
    nama_tim: 'Garuda AI Squad',
    nama_kegiatan: 'GEMASTIK XVIII Divisi Pengembangan Perangkat Lunak',
    kategori_kegiatan: 'Lomba',
    deskripsi: 'Mengembangkan aplikasi mobile pendamping belajar adaptif berbasis AI dan gamifikasi untuk mahasiswa.',
    kebutuhan: [
      { id: 'keb_demo_01', posisi: 'Mobile Developer', keahlian: 'Flutter, Dart, REST API', jumlah: 2 },
      { id: 'keb_demo_02', posisi: 'UI/UX Designer', keahlian: 'Figma, Design System, Prototyping', jumlah: 1 },
      { id: 'keb_demo_03', posisi: 'Backend Engineer', keahlian: 'Node.js, Express, MySQL', jumlah: 1 },
    ],
    anggota: [
      { id: 'ang_demo_01', id_pengguna: 'usr_rafa_02', posisi: 'Backend Engineer' },
    ],
  },
  {
    id_tim: 'tim_demo_02',
    id_pengguna: OWNER_DEMO_ID,
    nama_tim: 'KampusTrack Unand',
    nama_kegiatan: 'Unand Smart Campus Innovation Challenge 2026',
    kategori_kegiatan: 'Proyek',
    deskripsi: 'Platform pelacakan jadwal bus kampus, peta gedung perkuliahan, dan informasi layanan akademik terpadu.',
    kebutuhan: [
      { id: 'keb_demo_04', posisi: 'Flutter Developer', keahlian: 'Flutter, Google Maps, State Management', jumlah: 1 },
      { id: 'keb_demo_05', posisi: 'Data Analyst', keahlian: 'Python, SQL, Data Visualization', jumlah: 1 },
    ],
    anggota: [],
  },
  {
    id_tim: 'tim_demo_03',
    id_pengguna: 'usr_rafa_02',
    nama_tim: 'AgroSense IoT',
    nama_kegiatan: 'Program Kreativitas Mahasiswa Karsa Cipta (PKM-KC) 2026',
    kategori_kegiatan: 'Penelitian',
    deskripsi: 'Rancang bangun sistem monitoring kelembapan tanah dan irigasi otomatis berbasis sensor IoT serta aplikasi Android.',
    kebutuhan: [
      { id: 'keb_demo_06', posisi: 'IoT Engineer', keahlian: 'ESP32, MQTT, Sensor Kalibrasi', jumlah: 1 },
      { id: 'keb_demo_07', posisi: 'Mobile App Developer', keahlian: 'Flutter, Firebase, REST API', jumlah: 2 },
    ],
    anggota: [
      { id: 'ang_demo_02', id_pengguna: OWNER_DEMO_ID, posisi: 'Mobile App Developer' },
    ],
  },
  {
    id_tim: 'tim_demo_04',
    id_pengguna: CANDIDATE_DEMO_ID,
    nama_tim: 'NutriScan AI',
    nama_kegiatan: 'Program Kreativitas Mahasiswa Riset Eksakta (PKM-RE) 2026',
    kategori_kegiatan: 'Penelitian',
    deskripsi: 'Riset deteksi kesegaran bahan pangan lokal Sumatera Barat menggunakan computer vision dan analisis nutrisi.',
    kebutuhan: [
      { id: 'keb_demo_08', posisi: 'Machine Learning Engineer', keahlian: 'Python, PyTorch, Computer Vision', jumlah: 1 },
      { id: 'keb_demo_09', posisi: 'UI/UX Researcher', keahlian: 'Figma, User Testing, Wireframing', jumlah: 1 },
    ],
    anggota: [
      { id: 'ang_demo_03', id_pengguna: 'usr_1797121912659', posisi: 'Machine Learning Engineer' },
    ],
  },
  {
    id_tim: 'tim_demo_05',
    id_pengguna: 'usr_diva_03',
    nama_tim: 'InklusiEdu UX',
    nama_kegiatan: 'Lomba Inovasi Digital Mahasiswa (LIDM) 2026',
    kategori_kegiatan: 'Lomba',
    deskripsi: 'Merancang media pembelajaran inklusif dengan fitur pembaca layar dan kuis interaktif bagi siswa disabilitas.',
    kebutuhan: [
      { id: 'keb_demo_10', posisi: 'Frontend Flutter', keahlian: 'Flutter, Accessibility, Animation', jumlah: 1 },
      { id: 'keb_demo_11', posisi: 'QA & Usability Tester', keahlian: 'Usability Testing, Black-box Testing', jumlah: 1 },
    ],
    anggota: [
      { id: 'ang_demo_04', id_pengguna: 'usr_1797146394857', posisi: 'QA & Usability Tester' },
    ],
  },
  {
    id_tim: 'tim_demo_06',
    id_pengguna: 'usr_diva_03',
    nama_tim: 'RuangKarya Unand',
    nama_kegiatan: 'Proyek Inkubasi Digital Mahasiswa FTI 2026',
    kategori_kegiatan: 'Proyek',
    deskripsi: 'Portal kurasi portofolio proyek mahasiswa lintas jurusan untuk mempermudah kolaborasi riset dan rekrutmen.',
    kebutuhan: [
      { id: 'keb_demo_12', posisi: 'Fullstack Developer', keahlian: 'Node.js, React, MySQL', jumlah: 2 },
      { id: 'keb_demo_13', posisi: 'UI/UX Designer', keahlian: 'Figma, Design System', jumlah: 1 },
    ],
    anggota: [
      { id: 'ang_demo_05', id_pengguna: 'usr_1796886893557', posisi: 'Fullstack Developer' },
    ],
  },
  {
    id_tim: 'tim_demo_07',
    id_pengguna: 'usr_1796886893557',
    nama_tim: 'EcoRoute Padang',
    nama_kegiatan: 'COMPFEST 18 Smart City & Sustainability Track',
    kategori_kegiatan: 'Lomba',
    deskripsi: 'Aplikasi pemetaan rute transportasi ramah lingkungan dan estimasi emisi karbon harian bagi warga kampus.',
    kebutuhan: [
      { id: 'keb_demo_14', posisi: 'Mobile Developer', keahlian: 'Flutter, Location Services, REST API', jumlah: 1 },
      { id: 'keb_demo_15', posisi: 'UI/UX Designer', keahlian: 'Figma, Prototyping', jumlah: 1 },
    ],
    anggota: [],
  },
  {
    id_tim: 'tim_demo_08',
    id_pengguna: 'usr_rafa_02',
    nama_tim: 'Panitia TechFest Unand',
    nama_kegiatan: 'Seminar Nasional & Expo Inovasi Teknologi FTI 2026',
    kategori_kegiatan: 'Lainnya',
    deskripsi: 'Tim inti penyelenggara pameran karya teknologi mahasiswa, talkshow industri, dan kompetisi ide bisnis digital.',
    kebutuhan: [
      { id: 'keb_demo_16', posisi: 'Media & Desain Publikasi', keahlian: 'Figma, Canva, Copywriting', jumlah: 2 },
      { id: 'keb_demo_17', posisi: 'Koordinator Acara', keahlian: 'Manajemen Acara, Komunikasi Tim', jumlah: 1 },
    ],
    anggota: [
      { id: 'ang_demo_06', id_pengguna: 'usr_1792517065153', posisi: 'Media & Desain Publikasi' },
    ],
  },
];

async function run() {
  const connection = await db.getConnection();
  try {
    console.log('⏳ Memulai pembersihan & pengisian data demo presentasi...');
    await connection.beginTransaction();

    // 1. Bersihkan data transaksional & tim uji coba lama (TIDAK menyentuh Perangkat_Notifikasi!)
    await connection.query('DELETE FROM Notifikasi');
    await connection.query('DELETE FROM Pengajuan_Anggota');
    await connection.query('DELETE FROM Pengajuan_Bergabung_Tim');
    await connection.query('DELETE FROM Anggota_Tim');
    await connection.query('DELETE FROM Dokumen_Pendukung');
    await connection.query('DELETE FROM Kebutuhan_Anggota_Tim');
    await connection.query('DELETE FROM Data_Tim');

    // 2. Pastikan password akun dummy aman jika belum diset, dan lengkapi profil kosong untuk Talenta
    const defaultHash = await bcrypt.hash('SandiAman123!', 10);
    await connection.query(
      'UPDATE Pengguna SET kata_sandi = ? WHERE kata_sandi IS NULL OR kata_sandi = ""',
      [defaultHash]
    );

    for (const item of EXTRA_PROFILE_ENRICHMENT) {
      const [userRows] = await connection.query(
        'SELECT id_pengguna, foto_profil FROM Pengguna WHERE id_pengguna = ?',
        [item.id_pengguna]
      );
      if (userRows.length === 0) continue;

      if (!userRows[0].foto_profil && item.defaultAvatar) {
        await connection.query(
          'UPDATE Pengguna SET foto_profil = ? WHERE id_pengguna = ?',
          [item.defaultAvatar, item.id_pengguna]
        );
      }

      if (item.dataDiri) {
        await connection.query(
          `INSERT INTO Data_Diri (id_pengguna, deskripsi_singkat, kontak, program_studi, fakultas, ipk)
           VALUES (?, ?, ?, ?, ?, ?)
           ON DUPLICATE KEY UPDATE
             deskripsi_singkat = VALUES(deskripsi_singkat),
             kontak = VALUES(kontak),
             program_studi = VALUES(program_studi),
             fakultas = VALUES(fakultas),
             ipk = VALUES(ipk)`,
          [
            item.id_pengguna,
            item.dataDiri.deskripsi_singkat,
            item.dataDiri.kontak,
            item.dataDiri.program_studi,
            item.dataDiri.fakultas,
            item.dataDiri.ipk,
          ]
        );
      }

      if (item.medsos) {
        await connection.query('DELETE FROM Media_Sosial WHERE id_pengguna = ?', [item.id_pengguna]);
        for (const s of item.medsos) {
          await connection.query(
            'INSERT INTO Media_Sosial (id_media_sosial, id_pengguna, nama_media_sosial, link_media_sosial) VALUES (?, ?, ?, ?)',
            [s.id, item.id_pengguna, s.nama, s.link]
          );
        }
      }

      if (item.minat) {
        await connection.query('DELETE FROM Data_Minat WHERE id_pengguna = ?', [item.id_pengguna]);
        for (const m of item.minat) {
          await connection.query(
            'INSERT INTO Data_Minat (id_minat, id_pengguna, minat, deskripsi_minat) VALUES (?, ?, ?, ?)',
            [m.id, item.id_pengguna, m.minat, m.deskripsi]
          );
        }
      }

      if (item.keahlian) {
        await connection.query('DELETE FROM Data_Keahlian WHERE id_pengguna = ?', [item.id_pengguna]);
        for (const k of item.keahlian) {
          await connection.query(
            'INSERT INTO Data_Keahlian (id_keahlian, id_pengguna, keahlian, deskripsi_keahlian) VALUES (?, ?, ?, ?)',
            [k.id, item.id_pengguna, k.keahlian, k.deskripsi]
          );
        }
      }

      if (item.pengalaman) {
        await connection.query('DELETE FROM Data_Pengalaman WHERE id_pengguna = ?', [item.id_pengguna]);
        for (const e of item.pengalaman) {
          await connection.query(
            'INSERT INTO Data_Pengalaman (id_pengalaman, id_pengguna, nama_kegiatan, peran, tahun, deskripsi_pengalaman) VALUES (?, ?, ?, ?, ?, ?)',
            [e.id, item.id_pengguna, e.nama_kegiatan, e.peran, e.tahun, e.deskripsi_pengalaman]
          );
        }
      }
    }

    // 3. Insert 8 tim rapi di 4 kategori + kebutuhan + anggota awal
    for (let idx = 0; idx < TEAMS.length; idx++) {
      const t = TEAMS[idx];
      await connection.query(
        `INSERT INTO Data_Tim (id_tim, id_pengguna, nama_tim, nama_kegiatan, kategori_kegiatan, deskripsi, status_tim)
         VALUES (?, ?, ?, ?, ?, ?, 'terbuka')`,
        [t.id_tim, t.id_pengguna, t.nama_tim, t.nama_kegiatan, t.kategori_kegiatan, t.deskripsi]
      );

      for (const k of t.kebutuhan) {
        await connection.query(
          `INSERT INTO Kebutuhan_Anggota_Tim (id_kebutuhan, id_tim, posisi_dibutuhkan, keahlian_dibutuhkan, jumlah_anggota_dibutuhkan)
           VALUES (?, ?, ?, ?, ?)`,
          [k.id, t.id_tim, k.posisi, k.keahlian, k.jumlah]
        );
      }

      for (const a of t.anggota) {
        await connection.query(
          `INSERT INTO Anggota_Tim (id_anggota_tim, id_tim, id_pengguna, posisi)
           VALUES (?, ?, ?, ?)`,
          [a.id, t.id_tim, a.id_pengguna, a.posisi]
        );
      }
    }

    // 4. State awal Pengajuan Bergabung (Modul 3):
    // - Farrel melamar ke Garuda AI Squad (milik Fuadi) -> menunggu (siap di-Terima/Tolak dengan alasan saat demo!)
    // - Fuadi sudah diterima di AgroSense IoT (konsisten dengan Anggota_Tim di atas)
    // - Ferdian punya 1 riwayat ditolak agar filter Status terlihat lengkap
    await connection.query(
      `INSERT INTO Pengajuan_Bergabung_Tim (id_pengajuan_bergabung_tim, id_tim, id_pengguna, posisi, pesan_pengajuan, status_pengajuan)
       VALUES
       ('pbg_demo_01', 'tim_demo_01', 'usr_1792519006457', 'UI/UX Designer', 'Halo Fuadi, saya berpengalaman merancang design system dan prototipe interaktif di Figma untuk lomba GEMASTIK.', 'menunggu'),
       ('pbg_demo_02', 'tim_demo_03', ?, 'Mobile App Developer', 'Saya siap membantu membangun aplikasi monitoring IoT berbasis Flutter dan integrasi REST API.', 'diterima'),
       ('pbg_demo_03', 'tim_demo_05', 'usr_1792517065153', 'QA & Usability Tester', 'Saya ingin berkontribusi melakukan usability testing untuk media pembelajaran inklusif.', 'ditolak')`,
      [OWNER_DEMO_ID]
    );

    // 5. State awal Undangan Anggota (Modul 4):
    // - Fuadi mengundang Nayla ke KampusTrack Unand sebagai Data Analyst -> menunggu (siap di-Terima/Tolak dengan alasan di HP Nayla!)
    // - Rafa mengundang Ferdian ke Panitia TechFest Unand -> diterima
    await connection.query(
      `INSERT INTO Pengajuan_Anggota (id_pengajuan_anggota, id_tim, id_pengguna, posisi, pesan_pengajuan, status_pengajuan)
       VALUES
       ('pga_demo_01', 'tim_demo_02', ?, 'Data Analyst', 'Halo Nayla, kami membutuhkan keahlian analisis datamu untuk mengolah rute bus kampus pada proyek KampusTrack Unand.', 'menunggu'),
       ('pga_demo_02', 'tim_demo_08', 'usr_1792517065153', 'Media & Desain Publikasi', 'Ayo bergabung di divisi desain dan publikasi TechFest FTI Unand 2026!', 'diterima')`,
      [CANDIDATE_DEMO_ID]
    );

    // 6. Notifikasi awal yang rapi (hanya dari 4 alur resmi!)
    await connection.query(
      `INSERT INTO Notifikasi (id_notifikasi, id_pengguna, id_pengajuan_bergabung_tim, id_pengajuan_anggota, jenis_notifikasi, pesan_notifikasi, status_dibaca)
       VALUES
       ('notif_demo_01', ?, 'pbg_demo_01', NULL, 'pengajuan_masuk', 'Farrel Ghufran Rahman mengajukan lamaran untuk posisi UI/UX Designer pada tim "Garuda AI Squad".', FALSE),
       ('notif_demo_02', ?, NULL, 'pga_demo_01', 'undangan_masuk', 'Anda menerima undangan untuk bergabung ke tim "KampusTrack Unand" sebagai Data Analyst.', FALSE),
       ('notif_demo_03', ?, 'pbg_demo_02', NULL, 'pengajuan_diterima', 'Selamat! Pengajuan bergabung Anda untuk posisi Mobile App Developer pada tim "AgroSense IoT" telah diterima.', TRUE),
       ('notif_demo_04', 'usr_rafa_02', NULL, 'pga_demo_02', 'undangan_diterima', 'Kabar baik! Ferdian Rahman menerima undangan bergabung ke tim "Panitia TechFest Unand" untuk posisi Media & Desain Publikasi.', TRUE)`,
      [OWNER_DEMO_ID, CANDIDATE_DEMO_ID, OWNER_DEMO_ID]
    );

    await connection.commit();
    console.log('✅ Seeder demo presentasi selesai dijalankan!');
    console.log('   - Tim aktif: 8 tim (3 Lomba, 2 Penelitian, 2 Proyek, 1 Lainnya)');
    console.log('   - Pengajuan bergabung: 3 (1 menunggu untuk demo Modul 3)');
    console.log('   - Undangan anggota: 2 (1 menunggu untuk demo Modul 4)');
    console.log('   - Notifikasi: 4 contoh bersih (hanya 4 alur resmi)');
  } catch (err) {
    await connection.rollback();
    console.error('❌ Gagal menjalankan seeder demo:', err.message);
    process.exitCode = 1;
  } finally {
    connection.release();
    await db.end();
  }
}

run();
