const express = require('express');
const router = express.Router();
const path = require('path');
const fs = require('fs');
const multer = require('multer');
const jwt = require('jsonwebtoken');
const db = require('../config/db');

// Konfigurasi Multer MemoryStorage agar aman di Vercel Serverless dan tetap bisa disimpan ke DB & disk lokal
const isVercel = process.env.VERCEL || process.env.AWS_LAMBDA_FUNCTION_NAME;
const storage = multer.memoryStorage();

const DOKUMEN_COLS = 'id_dokumen, id_tim, jenis_dokumen, nama_file, path_file, urutan, uploaded_at';

let hasEnsuredFileDataColumn = false;
async function ensureFileDataColumn() {
  if (hasEnsuredFileDataColumn) return;
  try {
    await db.query('ALTER TABLE Dokumen_Pendukung ADD COLUMN file_data LONGBLOB NULL');
  } catch (err) {
    // 1060 = ER_DUP_FIELDNAME (kolom sudah ada)
    if (err.errno !== 1060 && !String(err.message || '').includes('Duplicate column')) {
      console.error('Gagal memastikan kolom file_data:', err.message);
    }
  }
  hasEnsuredFileDataColumn = true;
}

function saveTeamFileLocallyIfDev(filename, buffer) {
  if (isVercel || !buffer) return;
  try {
    const dir = path.join(__dirname, '../../storage/teams');
    if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
    fs.writeFileSync(path.join(dir, filename), buffer);
  } catch (err) {
    console.error('Gagal menyimpan salinan file lokal:', err.message);
  }
}

const MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024; // Maksimal 5 MB per file
const ALLOWED_CATEGORIES = ['Lomba', 'Penelitian', 'Proyek', 'Lainnya'];
const ALLOWED_STATUSES = ['terbuka', 'tertutup'];
const MAX_DESCRIPTION_WORDS = 250;

function countWords(text) {
  return String(text || '')
    .trim()
    .split(/\s+/)
    .filter(Boolean).length;
}

function detectFileSignature(buffer) {
  if (!Buffer.isBuffer(buffer) || buffer.length < 4) return null;

  // JPEG: FF D8 FF
  if (buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return { kind: 'image', ext: '.jpg', mime: 'image/jpeg' };
  }

  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (
    buffer.length >= 8 &&
    buffer[0] === 0x89 &&
    buffer[1] === 0x50 &&
    buffer[2] === 0x4e &&
    buffer[3] === 0x47 &&
    buffer[4] === 0x0d &&
    buffer[5] === 0x0a &&
    buffer[6] === 0x1a &&
    buffer[7] === 0x0a
  ) {
    return { kind: 'image', ext: '.png', mime: 'image/png' };
  }

  // WEBP: RIFF....WEBP
  if (
    buffer.length >= 12 &&
    buffer.subarray(0, 4).toString('ascii') === 'RIFF' &&
    buffer.subarray(8, 12).toString('ascii') === 'WEBP'
  ) {
    return { kind: 'image', ext: '.webp', mime: 'image/webp' };
  }

  // PDF: %PDF-
  const headerSlice = buffer.subarray(0, Math.min(buffer.length, 16)).toString('ascii');
  if (headerSlice.includes('%PDF-')) {
    return { kind: 'pdf', ext: '.pdf', mime: 'application/pdf' };
  }

  return null;
}

function sanitizeDisplayFileName(rawName, fallbackExt) {
  const base = path.basename(String(rawName || 'dokumen')).replace(/[^\w.\- ]+/g, '_').trim();
  if (!base) return `dokumen${fallbackExt}`;
  return base.slice(0, 120);
}

function validateAndVerifyTeamFiles(files, body) {
  if (!Array.isArray(files) || files.length === 0) return { ok: true, verified: [] };
  if (files.length > 10) {
    return { ok: false, message: 'Maksimal 10 dokumen pendukung dalam satu unggahan.' };
  }

  const verified = [];
  for (let i = 0; i < files.length; i++) {
    const file = files[i];
    if (!file || !Buffer.isBuffer(file.buffer) || file.buffer.length === 0) {
      return { ok: false, message: 'Berkas unggahan kosong atau rusak.' };
    }
    if (file.buffer.length > MAX_FILE_SIZE_BYTES) {
      return { ok: false, message: `Ukuran berkas "${file.originalname}" melebihi batas maksimal 5 MB.` };
    }

    const sig = detectFileSignature(file.buffer);
    if (!sig) {
      return {
        ok: false,
        message: `Berkas "${file.originalname}" ditolak karena isi file tidak sesuai format foto (JPG/PNG/WEBP) atau PDF yang valid.`
      };
    }

    const fromBracketKey = body?.[`jenis_dokumen[${i}]`];
    const fromArray = Array.isArray(body?.jenis_dokumen) ? body.jenis_dokumen[i] : body?.jenis_dokumen;
    const rawJenis = String(fromBracketKey ?? fromArray ?? '').trim().toLowerCase();
    const jenis =
      rawJenis === 'panduan' || (!rawJenis && sig.kind === 'pdf') ? 'panduan' : 'poster';

    if (jenis === 'poster' && sig.kind !== 'image') {
      return {
        ok: false,
        message: `Poster "${file.originalname}" harus berupa foto (JPG, PNG, atau WEBP), bukan PDF atau format lain.`
      };
    }
    if (jenis === 'panduan' && sig.kind !== 'pdf' && sig.kind !== 'image') {
      return {
        ok: false,
        message: `Panduan "${file.originalname}" hanya menerima dokumen PDF atau foto dari kamera.`
      };
    }

    verified.push({
      file,
      jenis,
      ext: sig.ext,
      displayName: sanitizeDisplayFileName(file.originalname, sig.ext),
    });
  }

  return { ok: true, verified };
}

function validateTeamPayload({ nama_tim, nama_kegiatan, kategori_kegiatan, deskripsi, status_tim, kebutuhan, isUpdate = false }) {
  const cleanNamaTim = String(nama_tim || '').trim();
  const cleanNamaKegiatan = String(nama_kegiatan || '').trim();
  const cleanKategori = String(kategori_kegiatan || '').trim();
  const cleanDeskripsi = String(deskripsi || '').trim();

  if (!cleanNamaTim || cleanNamaTim.length < 3 || cleanNamaTim.length > 100) {
    return { ok: false, message: 'Nama tim wajib diisi (3–100 karakter).' };
  }
  if (!cleanNamaKegiatan || cleanNamaKegiatan.length < 3 || cleanNamaKegiatan.length > 150) {
    return { ok: false, message: 'Nama kegiatan wajib diisi (3–150 karakter).' };
  }
  if (!isUpdate && !ALLOWED_CATEGORIES.includes(cleanKategori)) {
    return { ok: false, message: `Kategori kegiatan harus salah satu dari: ${ALLOWED_CATEGORIES.join(', ')}.` };
  }
  if (isUpdate && status_tim !== undefined && status_tim !== null && String(status_tim).trim() !== '') {
    const cleanStatus = String(status_tim).trim().toLowerCase();
    if (!ALLOWED_STATUSES.includes(cleanStatus)) {
      return { ok: false, message: 'Status tim harus "terbuka" atau "tertutup".' };
    }
  }
  if (!cleanDeskripsi) {
    return { ok: false, message: 'Deskripsi tim wajib diisi.' };
  }
  const wordCount = countWords(cleanDeskripsi);
  if (wordCount > MAX_DESCRIPTION_WORDS) {
    return {
      ok: false,
      message: `Deskripsi tim maksimal ${MAX_DESCRIPTION_WORDS} kata (saat ini ${wordCount} kata).`
    };
  }

  if (kebutuhan !== undefined && kebutuhan !== null) {
    if (!Array.isArray(kebutuhan) || kebutuhan.length === 0) {
      return { ok: false, message: 'Minimal harus ada 1 kebutuhan posisi anggota tim.' };
    }
    for (let i = 0; i < kebutuhan.length; i++) {
      const item = kebutuhan[i] || {};
      const posisi = String(item.posisi_dibutuhkan || '').trim();
      const keahlian = String(item.keahlian_dibutuhkan || '').trim();
      const jumlah = Number(item.jumlah_anggota_dibutuhkan ?? 1);
      if (!posisi || posisi.length > 80) {
        return { ok: false, message: `Posisi dibutuhkan pada baris ${i + 1} wajib diisi (maks. 80 karakter).` };
      }
      if (!keahlian || keahlian.length > 150) {
        return { ok: false, message: `Keahlian dibutuhkan pada baris ${i + 1} wajib diisi (maks. 150 karakter).` };
      }
      if (!Number.isInteger(jumlah) || jumlah < 1 || jumlah > 50) {
        return { ok: false, message: `Jumlah anggota pada posisi "${posisi}" harus antara 1 hingga 50.` };
      }
    }
  }

  return {
    ok: true,
    cleanNamaTim,
    cleanNamaKegiatan,
    cleanKategori,
    cleanDeskripsi,
  };
}

const upload = multer({
  storage,
  limits: { fileSize: MAX_FILE_SIZE_BYTES, files: 10 },
  fileFilter: (req, file, cb) => {
    const ext = path.extname(file.originalname || '').toLowerCase();
    const allowedExt = ['.jpg', '.jpeg', '.png', '.webp', '.pdf'];
    const allowedMime = [
      'image/jpeg',
      'image/jpg',
      'image/png',
      'image/webp',
      'application/pdf',
      'application/octet-stream',
    ];
    if (allowedExt.includes(ext) && allowedMime.includes((file.mimetype || '').toLowerCase())) {
      return cb(null, true);
    }
    cb(new Error('Format file tidak didukung. Hanya menerima foto (JPG/PNG/WEBP) atau PDF.'));
  }
});

// Middleware penanganan upload untuk memastikan respon error selalu berformat JSON
const handleUpload = (req, res, next) => {
  upload.any()(req, res, (err) => {
    if (err) {
      console.error('Multer upload error:', err);
      if (err.code === 'LIMIT_FILE_SIZE') {
        return res.status(413).json({
          success: false,
          message: 'Ukuran berkas melebihi batas maksimal 5 MB.'
        });
      }
      return res.status(400).json({
        success: false,
        message: err.message || 'Gagal memproses berkas unggahan.'
      });
    }
    next();
  });
};


// Helper: Ekstraksi ID Pengguna dari Header Authorization JWT / Query / Body
const getAuthUserId = (req) => {
  try {
    const authHeader = req.headers.authorization;
    if (authHeader && authHeader.startsWith('Bearer ')) {
      const token = authHeader.split(' ')[1];
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'myteam_secret');
      if (decoded && decoded.id_pengguna) {
        return decoded.id_pengguna;
      }
    }
  } catch (err) { }
  return req.body?.id_pengguna || req.query?.id_pengguna || req.headers['x-user-id'] || 'usr_rafa_02';
};

// GET /api/v1/teams/feed (FR-13, FR-14: Feed & Filter Tim)
router.get('/feed', async (req, res) => {
  try {
    const { search, kategori, keahlian } = req.query;
    let query = `
      SELECT dt.*, p.nama_pengguna, p.foto_profil 
      FROM Data_Tim dt
      JOIN Pengguna p ON dt.id_pengguna = p.id_pengguna
      WHERE dt.status_tim = 'terbuka'
    `;
    const params = [];

    if (search && search.trim() !== '') {
      const term = `%${search.trim()}%`;
      query += ` AND (
        dt.nama_tim LIKE ? 
        OR dt.nama_kegiatan LIKE ? 
        OR dt.deskripsi LIKE ?
        OR EXISTS (
          SELECT 1 FROM Kebutuhan_Anggota_Tim kat 
          WHERE kat.id_tim = dt.id_tim 
            AND (kat.keahlian_dibutuhkan LIKE ? OR kat.posisi_dibutuhkan LIKE ?)
        )
      )`;
      params.push(term, term, term, term, term);
    }
    if (kategori && kategori !== 'Semua' && kategori.trim() !== '') {
      query += ` AND dt.kategori_kegiatan = ?`;
      params.push(kategori.trim());
    }
    if (keahlian && keahlian.trim() !== '') {
      const skillTerm = `%${keahlian.trim()}%`;
      query += ` AND EXISTS (
        SELECT 1 FROM Kebutuhan_Anggota_Tim kat 
        WHERE kat.id_tim = dt.id_tim 
          AND (kat.keahlian_dibutuhkan LIKE ? OR kat.posisi_dibutuhkan LIKE ?)
      )`;
      params.push(skillTerm, skillTerm);
    }

    query += ` ORDER BY dt.created_at DESC`;

    const [teams] = await db.query(query, params);

    if (teams.length > 0) {
      const teamIds = teams.map(t => t.id_tim);
      const ph = teamIds.map(() => '?').join(', ');

      const [
        [allKebutuhan],
        [allDokumen],
        [allMembers]
      ] = await Promise.all([
        db.query(`SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim IN (${ph})`, teamIds),
        db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim IN (${ph}) ORDER BY urutan ASC`, teamIds),
        db.query(`SELECT id_tim, posisi FROM Anggota_Tim WHERE id_tim IN (${ph})`, teamIds)
      ]);

      const kebutuhanMap = new Map();
      for (const row of allKebutuhan) {
        if (!kebutuhanMap.has(row.id_tim)) kebutuhanMap.set(row.id_tim, []);
        kebutuhanMap.get(row.id_tim).push(row);
      }

      const dokumenMap = new Map();
      for (const row of allDokumen) {
        if (!dokumenMap.has(row.id_tim)) dokumenMap.set(row.id_tim, []);
        dokumenMap.get(row.id_tim).push(row);
      }

      const countMap = new Map();
      const posCountMap = new Map();
      for (const row of allMembers) {
        countMap.set(row.id_tim, (countMap.get(row.id_tim) || 0) + 1);
        const posKey = `${row.id_tim}::${String(row.posisi || '').trim().toLowerCase()}`;
        posCountMap.set(posKey, (posCountMap.get(posKey) || 0) + 1);
      }

      for (const team of teams) {
        team.pembuat_tim = {
          id_pengguna: team.id_pengguna,
          nama_pengguna: team.nama_pengguna,
          foto_profil: team.foto_profil
        };
        const teamKebutuhan = (kebutuhanMap.get(team.id_tim) || []).map((k) => {
          const posKey = `${team.id_tim}::${String(k.posisi_dibutuhkan || '').trim().toLowerCase()}`;
          return {
            ...k,
            jumlah_terisi: posCountMap.get(posKey) || 0
          };
        });
        team.kebutuhan_tim = teamKebutuhan;
        team.dokumen_pendukung = dokumenMap.get(team.id_tim) || [];
        team.total_anggota_saat_ini = countMap.get(team.id_tim) || 0;
      }
    }

    return res.json({
      success: true,
      message: 'Feed tim berhasil diambil',
      data: teams
    });
  } catch (error) {
    console.error('Error feed teams:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// GET /api/v1/teams/feed/:id_tim (FR-15: Detail Tim dari Feed)
router.get('/feed/:id_tim', async (req, res) => {
  try {
    const { id_tim } = req.params;
    const currentUserId = getAuthUserId(req);

    const [teams] = await db.query(`
      SELECT dt.*, 
             p.nama_pengguna, p.foto_profil, p.nim,
             dd.program_studi, dd.fakultas, dd.kontak
      FROM Data_Tim dt
      JOIN Pengguna p ON dt.id_pengguna = p.id_pengguna
      LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
      WHERE dt.id_tim = ?
    `, [id_tim]);

    if (teams.length === 0) {
      return res.status(404).json({ success: false, message: 'Tim tidak ditemukan.' });
    }

    const team = teams[0];
    const [
      [kebutuhan],
      [dokumen],
      [anggota],
      pendingRes
    ] = await Promise.all([
      db.query('SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim = ?', [id_tim]),
      db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim = ? ORDER BY urutan ASC`, [id_tim]),
      db.query(`
        SELECT at.*, 
               p.nama_pengguna, p.foto_profil, p.nim,
               dd.program_studi, dd.fakultas
        FROM Anggota_Tim at
        JOIN Pengguna p ON at.id_pengguna = p.id_pengguna
        LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
        WHERE at.id_tim = ?
        ORDER BY at.joined_at ASC
      `, [id_tim]),
      currentUserId
        ? db.query(`
            SELECT id_pengajuan_bergabung_tim 
            FROM Pengajuan_Bergabung_Tim 
            WHERE id_tim = ? AND id_pengguna = ? AND status_pengajuan = 'menunggu'
            LIMIT 1
          `, [id_tim, currentUserId])
        : Promise.resolve([[]])
    ]);

    team.kebutuhan_tim = kebutuhan;
    team.dokumen_pendukung = dokumen;
    team.anggota_tim = anggota;
    team.total_anggota_saat_ini = anggota.length;

    team.pembuat_tim = {
      id_pengguna: team.id_pengguna,
      nama_pengguna: team.nama_pengguna,
      foto_profil: team.foto_profil,
      nim: team.nim,
      program_studi: team.program_studi,
      fakultas: team.fakultas,
      kontak: team.kontak
    };

    const hasPending = pendingRes[0].length > 0;

    const isPembuat = currentUserId ? (team.id_pengguna === currentUserId) : false;
    const isAnggota = currentUserId ? anggota.some(a => a.id_pengguna === currentUserId) : false;

    team.user_status = {
      is_pembuat: isPembuat,
      is_anggota: isAnggota,
      has_pending_application: hasPending
    };

    return res.json({
      success: true,
      message: 'Detail tim berhasil dimuat',
      data: team
    });
  } catch (error) {
    console.error('Error detail team:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// GET /api/v1/teams/my-teams (FR-09: Daftar Tim Saya)
router.get('/my-teams', async (req, res) => {
  try {
    const id_pengguna = getAuthUserId(req);
    const [rows] = await db.query(`
      SELECT dt.*,
        CASE WHEN dt.id_pengguna = ? THEN 'pemilik' ELSE 'anggota' END AS peran
      FROM Data_Tim dt
      WHERE dt.id_pengguna = ?
        OR EXISTS (
          SELECT 1
          FROM Anggota_Tim at
          WHERE at.id_tim = dt.id_tim AND at.id_pengguna = ?
        )
      ORDER BY dt.created_at DESC
    `, [id_pengguna, id_pengguna, id_pengguna]);

    if (rows.length > 0) {
      const teamIds = rows.map(t => t.id_tim);
      const ph = teamIds.map(() => '?').join(', ');

      const [
        [allKebutuhan],
        [allDokumen],
        [allAnggota],
        [allPending]
      ] = await Promise.all([
        db.query(`SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim IN (${ph})`, teamIds),
        db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim IN (${ph}) ORDER BY urutan ASC`, teamIds),
        db.query(`
          SELECT at.*, p.nama_pengguna, p.foto_profil, dd.program_studi
          FROM Anggota_Tim at
          JOIN Pengguna p ON at.id_pengguna = p.id_pengguna
          LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
          WHERE at.id_tim IN (${ph})
        `, teamIds),
        db.query(
          `SELECT id_tim, COUNT(*) AS total FROM Pengajuan_Bergabung_Tim WHERE id_tim IN (${ph}) AND status_pengajuan = 'menunggu' GROUP BY id_tim`,
          teamIds
        )
      ]);

      const kebutuhanMap = new Map();
      for (const r of allKebutuhan) {
        if (!kebutuhanMap.has(r.id_tim)) kebutuhanMap.set(r.id_tim, []);
        kebutuhanMap.get(r.id_tim).push(r);
      }

      const dokumenMap = new Map();
      for (const r of allDokumen) {
        if (!dokumenMap.has(r.id_tim)) dokumenMap.set(r.id_tim, []);
        dokumenMap.get(r.id_tim).push(r);
      }

      const anggotaMap = new Map();
      for (const r of allAnggota) {
        if (!anggotaMap.has(r.id_tim)) anggotaMap.set(r.id_tim, []);
        anggotaMap.get(r.id_tim).push(r);
      }

      const pendingMap = new Map();
      for (const r of allPending) {
        pendingMap.set(r.id_tim, Number(r.total) || 0);
      }

      for (const team of rows) {
        team.kebutuhan_tim = kebutuhanMap.get(team.id_tim) || [];
        team.dokumen_pendukung = dokumenMap.get(team.id_tim) || [];
        team.anggota_tim = anggotaMap.get(team.id_tim) || [];
        team.pending_applications_count =
          team.peran === 'pemilik' ? (pendingMap.get(team.id_tim) || 0) : 0;
      }
    }

    return res.json({ success: true, data: rows });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
});

// POST /api/v1/teams (FR-08: Buat Tim Baru)
router.post('/', handleUpload, async (req, res) => {
  try {
    const id_pengguna = getAuthUserId(req);
    const { nama_tim, nama_kegiatan, kategori_kegiatan, deskripsi } = req.body;
    let kebutuhan = req.body.kebutuhan;
    if (typeof kebutuhan === 'string') {
      try {
        kebutuhan = JSON.parse(kebutuhan);
      } catch (_) {
        return res.status(422).json({
          success: false,
          message: 'Format data kebutuhan tim tidak valid.'
        });
      }
    }

    const validation = validateTeamPayload({
      nama_tim,
      nama_kegiatan,
      kategori_kegiatan,
      deskripsi,
      kebutuhan,
      isUpdate: false
    });
    if (!validation.ok) {
      return res.status(422).json({ success: false, message: validation.message });
    }

    const fileCheck = validateAndVerifyTeamFiles(req.files, req.body);
    if (!fileCheck.ok) {
      return res.status(422).json({ success: false, message: fileCheck.message });
    }

    const id_tim = `tim_${Date.now()}`;

    await db.query(
      'INSERT INTO Data_Tim (id_tim, id_pengguna, nama_tim, nama_kegiatan, kategori_kegiatan, deskripsi, status_tim) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        id_tim,
        id_pengguna,
        validation.cleanNamaTim,
        validation.cleanNamaKegiatan,
        validation.cleanKategori,
        validation.cleanDeskripsi,
        'terbuka'
      ]
    );

    // Kebutuhan posisi tim
    if (Array.isArray(kebutuhan)) {
      for (const item of kebutuhan) {
        await db.query(
          'INSERT INTO Kebutuhan_Anggota_Tim (id_kebutuhan, id_tim, posisi_dibutuhkan, keahlian_dibutuhkan, jumlah_anggota_dibutuhkan) VALUES (?, ?, ?, ?, ?)',
          [
            `keb_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
            id_tim,
            String(item.posisi_dibutuhkan).trim(),
            String(item.keahlian_dibutuhkan).trim(),
            Number(item.jumlah_anggota_dibutuhkan || 1)
          ]
        );
      }
    }

    // Dokumen pendukung yang diunggah (sudah terverifikasi magic bytes)
    if (fileCheck.verified.length > 0) {
      await ensureFileDataColumn();
      for (let i = 0; i < fileCheck.verified.length; i++) {
        const { file, jenis, ext, displayName } = fileCheck.verified[i];
        const id_dok = `dok_${Date.now()}_${i}`;
        const filename = `doc_${Date.now()}_${Math.random().toString(36).substr(2, 6)}${ext}`;
        const relativePath = `teams/${filename}`;

        saveTeamFileLocallyIfDev(filename, file.buffer);

        await db.query(
          'INSERT INTO Dokumen_Pendukung (id_dokumen, id_tim, jenis_dokumen, nama_file, path_file, urutan, file_data) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [id_dok, id_tim, jenis, displayName, relativePath, i + 1, file.buffer]
        );
      }
    }

    // Ambil data tim lengkap sesuai API specification contract v1.0.0
    const [createdRows] = await db.query('SELECT * FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    const createdTeam = createdRows[0];
    const [kebutuhanList] = await db.query('SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim = ?', [id_tim]);
    const [dokumenList] = await db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim = ? ORDER BY urutan ASC`, [id_tim]);
    createdTeam.kebutuhan_tim = kebutuhanList;
    createdTeam.dokumen_pendukung = dokumenList;
    createdTeam.anggota_tim = [];
    createdTeam.peran = 'pemilik';

    return res.status(201).json({
      success: true,
      message: 'Tim berhasil dibuat',
      data: createdTeam
    });
  } catch (error) {
    console.error('Error create team:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// GET /api/v1/teams/:id_tim/applications (FR-17: Pelamar Masuk ke Tim - Pembuat Tim)
router.get('/:id_tim/applications', async (req, res) => {
  try {
    const { id_tim } = req.params;
    const { status } = req.query;
    const id_pengguna = getAuthUserId(req);

    // 1. Validasi keberadaan tim dan otorisasi pembuat tim
    const [teamRows] = await db.query(
      'SELECT id_tim, id_pengguna, nama_tim, nama_kegiatan FROM Data_Tim WHERE id_tim = ?',
      [id_tim]
    );

    if (teamRows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Tim tidak ditemukan.'
      });
    }

    const team = teamRows[0];
    if (team.id_pengguna !== id_pengguna) {
      return res.status(403).json({
        success: false,
        message: 'Akses ditolak. Hanya pembuat tim yang dapat melihat daftar pengajuan ini.'
      });
    }

    // 2. Query data pelamar dengan join Pengguna dan Data_Diri
    let query = `
      SELECT 
        pbt.id_pengajuan_bergabung_tim,
        pbt.id_tim,
        pbt.id_pengguna,
        pbt.posisi,
        pbt.pesan_pengajuan,
        pbt.waktu_pengajuan,
        pbt.status_pengajuan,
        p.nama_pengguna,
        p.nim,
        p.foto_profil,
        dd.program_studi,
        dd.fakultas,
        dd.ipk,
        dd.kontak,
        dt.nama_tim,
        dt.nama_kegiatan
      FROM Pengajuan_Bergabung_Tim pbt
      JOIN Data_Tim dt ON pbt.id_tim = dt.id_tim
      JOIN Pengguna p ON pbt.id_pengguna = p.id_pengguna
      LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
      WHERE pbt.id_tim = ?
    `;
    const params = [id_tim];

    if (status && status !== 'Semua' && ['menunggu', 'diterima', 'ditolak'].includes(status.toString().toLowerCase().trim())) {
      query += ` AND LOWER(pbt.status_pengajuan) = ?`;
      params.push(status.toString().toLowerCase().trim());
    }

    query += ` ORDER BY pbt.waktu_pengajuan DESC`;

    const [rows] = await db.query(query, params);

    // 3. Hitung rekap counter status lamaran (FR-17)
    const [counts] = await db.query(`
      SELECT 
        COUNT(*) AS total,
        SUM(CASE WHEN status_pengajuan = 'menunggu' THEN 1 ELSE 0 END) AS menunggu,
        SUM(CASE WHEN status_pengajuan = 'diterima' THEN 1 ELSE 0 END) AS diterima,
        SUM(CASE WHEN status_pengajuan = 'ditolak' THEN 1 ELSE 0 END) AS ditolak
      FROM Pengajuan_Bergabung_Tim
      WHERE id_tim = ?
    `, [id_tim]);

    const summary = {
      total: Number(counts[0]?.total || 0),
      menunggu: Number(counts[0]?.menunggu || 0),
      diterima: Number(counts[0]?.diterima || 0),
      ditolak: Number(counts[0]?.ditolak || 0)
    };

    return res.json({
      success: true,
      message: 'Daftar pengajuan tim berhasil dimuat.',
      team: {
        id_tim: team.id_tim,
        nama_tim: team.nama_tim,
        nama_kegiatan: team.nama_kegiatan
      },
      summary,
      data: rows
    });
  } catch (error) {
    console.error('Error get team applications:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

// GET /api/v1/teams/:id_tim (FR-09: Detail Tim)
router.get('/:id_tim', async (req, res) => {
  try {
    const { id_tim } = req.params;
    const id_pengguna = getAuthUserId(req);
    const [teams] = await db.query(`
      SELECT dt.*, p.nama_pengguna, p.foto_profil,
        CASE WHEN dt.id_pengguna = ? THEN 'pemilik' ELSE 'anggota' END AS peran
      FROM Data_Tim dt
      JOIN Pengguna p ON dt.id_pengguna = p.id_pengguna
      WHERE dt.id_tim = ?
    `, [id_pengguna, id_tim]);

    if (teams.length === 0) return res.status(404).json({ success: false, message: 'Tim tidak ditemukan' });

    const team = teams[0];
    if (team.id_pengguna !== id_pengguna) {
      const [membership] = await db.query(
        'SELECT id_anggota_tim FROM Anggota_Tim WHERE id_tim = ? AND id_pengguna = ?',
        [id_tim, id_pengguna]
      );
      if (membership.length === 0) {
        return res.status(403).json({ success: false, message: 'Hanya pemilik atau anggota tim yang dapat melihat detail ini.' });
      }
    }

    const [kebutuhan] = await db.query('SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim = ?', [id_tim]);
    const [dokumen] = await db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim = ? ORDER BY urutan ASC`, [id_tim]);
    const [anggota] = await db.query(`
      SELECT at.*, p.nama_pengguna, p.foto_profil, dd.program_studi
      FROM Anggota_Tim at
      JOIN Pengguna p ON at.id_pengguna = p.id_pengguna
      LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
      WHERE at.id_tim = ?
    `, [id_tim]);

    team.kebutuhan_tim = kebutuhan;
    team.dokumen_pendukung = dokumen;
    team.anggota_tim = anggota;

    return res.json({ success: true, data: team });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
});

// POST /api/v1/teams/:id_tim/update (Alternatif multipart update FR-10)
router.post('/:id_tim/update', handleUpload, async (req, res) => {
  try {
    const { id_tim } = req.params;
    const { nama_tim, nama_kegiatan, deskripsi, status_tim } = req.body;
    let kebutuhan = req.body.kebutuhan;
    if (typeof kebutuhan === 'string') {
      try {
        kebutuhan = JSON.parse(kebutuhan);
      } catch (_) { }
    }

    const [existing] = await db.query('SELECT * FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    if (existing.length === 0) {
      return res.status(404).json({ success: false, message: 'Tim tidak ditemukan' });
    }
    const authUserId = getAuthUserId(req);
    if (existing[0].id_pengguna !== authUserId) {
      return res.status(403).json({
        success: false,
        message: 'Hanya pemilik tim yang dapat mengubah tim ini.'
      });
    }

    // Aturan Bisnis FR-10: kategori_kegiatan dikunci / tidak boleh diubah
    if (req.body.kategori_kegiatan && req.body.kategori_kegiatan !== existing[0].kategori_kegiatan) {
      return res.status(422).json({
        success: false,
        message: 'Kategori kegiatan dikunci dan tidak dapat diubah setelah tim dibuat.'
      });
    }

    const validation = validateTeamPayload({
      nama_tim,
      nama_kegiatan,
      deskripsi,
      status_tim,
      kebutuhan,
      isUpdate: true
    });
    if (!validation.ok) {
      return res.status(422).json({ success: false, message: validation.message });
    }

    const fileCheck = validateAndVerifyTeamFiles(req.files, req.body);
    if (!fileCheck.ok) {
      return res.status(422).json({ success: false, message: fileCheck.message });
    }

    const cleanStatus = status_tim ? String(status_tim).trim().toLowerCase() : existing[0].status_tim;
    await db.query(
      'UPDATE Data_Tim SET nama_tim = ?, nama_kegiatan = ?, deskripsi = ?, status_tim = ? WHERE id_tim = ?',
      [validation.cleanNamaTim, validation.cleanNamaKegiatan, validation.cleanDeskripsi, cleanStatus, id_tim]
    );

    if (Array.isArray(kebutuhan)) {
      await db.query('DELETE FROM Kebutuhan_Anggota_Tim WHERE id_tim = ?', [id_tim]);
      for (const item of kebutuhan) {
        await db.query(
          'INSERT INTO Kebutuhan_Anggota_Tim (id_kebutuhan, id_tim, posisi_dibutuhkan, keahlian_dibutuhkan, jumlah_anggota_dibutuhkan) VALUES (?, ?, ?, ?, ?)',
          [
            `keb_${Date.now()}_${Math.random().toString(36).substr(2, 4)}`,
            id_tim,
            String(item.posisi_dibutuhkan).trim(),
            String(item.keahlian_dibutuhkan).trim(),
            Number(item.jumlah_anggota_dibutuhkan || 1)
          ]
        );
      }
    }

    // Hapus dokumen pendukung lama yang ditandai dihapus oleh pemilik tim
    let deletedDokumenIds = req.body.deleted_dokumen_ids;
    if (typeof deletedDokumenIds === 'string') {
      try {
        deletedDokumenIds = JSON.parse(deletedDokumenIds);
      } catch (_) {
        deletedDokumenIds = [];
      }
    }
    if (Array.isArray(deletedDokumenIds) && deletedDokumenIds.length > 0) {
      const cleanIds = deletedDokumenIds.map(id => String(id).trim()).filter(Boolean);
      if (cleanIds.length > 0) {
        const placeholders = cleanIds.map(() => '?').join(', ');
        await db.query(
          `DELETE FROM Dokumen_Pendukung WHERE id_tim = ? AND id_dokumen IN (${placeholders})`,
          [id_tim, ...cleanIds]
        );
      }
    }

    if (fileCheck.verified.length > 0) {
      await ensureFileDataColumn();
      for (let i = 0; i < fileCheck.verified.length; i++) {
        const { file, jenis, ext, displayName } = fileCheck.verified[i];
        const id_dok = `dok_${Date.now()}_${i}`;
        const filename = `doc_${Date.now()}_${Math.random().toString(36).substr(2, 6)}${ext}`;
        const relativePath = `teams/${filename}`;

        // Jika mengunggah poster baru, hapus poster lama tim agar tidak menumpuk dan poster baru aktif tampil di kartu
        if (jenis === 'poster') {
          await db.query('DELETE FROM Dokumen_Pendukung WHERE id_tim = ? AND jenis_dokumen = ?', [id_tim, 'poster']);
        }

        saveTeamFileLocallyIfDev(filename, file.buffer);

        await db.query(
          'INSERT INTO Dokumen_Pendukung (id_dokumen, id_tim, jenis_dokumen, nama_file, path_file, urutan, file_data) VALUES (?, ?, ?, ?, ?, ?, ?)',
          [id_dok, id_tim, jenis, displayName, relativePath, i + 1, file.buffer]
        );
      }
    }

    // Ambil data tim terbaru
    const [teams] = await db.query('SELECT * FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    const team = teams[0] || {};
    team.peran = 'pemilik';
    const [kebutuhanList] = await db.query('SELECT * FROM Kebutuhan_Anggota_Tim WHERE id_tim = ?', [id_tim]);
    const [dokumenList] = await db.query(`SELECT ${DOKUMEN_COLS} FROM Dokumen_Pendukung WHERE id_tim = ? ORDER BY urutan ASC`, [id_tim]);
    const [anggotaList] = await db.query(`
      SELECT at.*, p.nama_pengguna, p.foto_profil, dd.program_studi
      FROM Anggota_Tim at
      JOIN Pengguna p ON at.id_pengguna = p.id_pengguna
      LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
      WHERE at.id_tim = ?
    `, [id_tim]);

    team.kebutuhan_tim = kebutuhanList;
    team.dokumen_pendukung = dokumenList;
    team.anggota_tim = anggotaList;

    return res.json({ success: true, message: 'Data tim berhasil diperbarui', data: team });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
});

// PUT /api/v1/teams/:id_tim (FR-10: Ubah Tim JSON)
router.put('/:id_tim', async (req, res) => {
  try {
    const { id_tim } = req.params;
    const { nama_tim, nama_kegiatan, deskripsi, status_tim } = req.body;

    const [existing] = await db.query('SELECT * FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    if (existing.length === 0) {
      return res.status(404).json({ success: false, message: 'Tim tidak ditemukan' });
    }
    if (existing[0].id_pengguna !== getAuthUserId(req)) {
      return res.status(403).json({ success: false, message: 'Hanya pemilik tim yang dapat mengubah tim ini.' });
    }

    // Aturan Bisnis FR-10: kategori_kegiatan dikunci / tidak boleh diubah
    if (req.body.kategori_kegiatan && req.body.kategori_kegiatan !== existing[0].kategori_kegiatan) {
      return res.status(422).json({
        success: false,
        message: 'Kategori kegiatan dikunci dan tidak dapat diubah setelah tim dibuat.'
      });
    }

    const validation = validateTeamPayload({
      nama_tim,
      nama_kegiatan,
      deskripsi,
      status_tim,
      isUpdate: true
    });
    if (!validation.ok) {
      return res.status(422).json({ success: false, message: validation.message });
    }

    const cleanStatus = status_tim ? String(status_tim).trim().toLowerCase() : existing[0].status_tim;
    await db.query(
      'UPDATE Data_Tim SET nama_tim = ?, nama_kegiatan = ?, deskripsi = ?, status_tim = ? WHERE id_tim = ?',
      [validation.cleanNamaTim, validation.cleanNamaKegiatan, validation.cleanDeskripsi, cleanStatus, id_tim]
    );
    return res.json({ success: true, message: 'Data tim berhasil diperbarui' });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
});

// DELETE /api/v1/teams/:id_tim (FR-11: Hapus Tim)
router.delete('/:id_tim', async (req, res) => {
  try {
    const { id_tim } = req.params;
    const [existing] = await db.query('SELECT id_tim, id_pengguna FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    if (existing.length === 0) {
      return res.status(404).json({ success: false, message: 'Tim tidak ditemukan' });
    }
    if (existing[0].id_pengguna !== getAuthUserId(req)) {
      return res.status(403).json({ success: false, message: 'Hanya pemilik tim yang dapat menghapus tim ini.' });
    }

    await db.query('DELETE FROM Data_Tim WHERE id_tim = ?', [id_tim]);
    return res.json({ success: true, message: 'Tim berhasil dihapus dari sistem.' });
  } catch (error) {
    return res.status(500).json({ success: false, message: error.message });
  }
});

module.exports = router;
