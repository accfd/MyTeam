const express = require('express');
const router = express.Router();
const jwt = require('jsonwebtoken');
const db = require('../config/db');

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
  } catch (err) {}
  return req.query?.id_pengguna || req.headers['x-user-id'] || null;
};

router.get('/search', async (req, res) => {
  try {
    const { q, keahlian, minat, page = 1, limit = 20 } = req.query;
    const offset = (parseInt(page) - 1) * parseInt(limit);
    const currentUserId = getAuthUserId(req);

    let query = `
      SELECT p.id_pengguna, p.nim, p.nama_pengguna, p.foto_profil,
             dd.program_studi, dd.fakultas, dd.ipk, dd.deskripsi_singkat
      FROM Pengguna p
      LEFT JOIN Data_Diri dd ON p.id_pengguna = dd.id_pengguna
      WHERE 1=1
    `;
    const params = [];

    if (currentUserId) {
      query += ` AND p.id_pengguna != ?`;
      params.push(currentUserId);
    }

    if (q) {
      query += ` AND (p.nama_pengguna LIKE ? OR dd.program_studi LIKE ? OR p.nim LIKE ?)`;
      params.push(`%${q}%`, `%${q}%`, `%${q}%`);
    }

    const [members] = await db.query(query, params);

    const filtered = [];
    if (members.length > 0) {
      const memberIds = members.map(m => m.id_pengguna);
      const ph = memberIds.map(() => '?').join(', ');

      const [
        [allKeahlian],
        [allMinat],
        [allExpCounts]
      ] = await Promise.all([
        db.query(`SELECT id_pengguna, keahlian FROM Data_Keahlian WHERE id_pengguna IN (${ph})`, memberIds),
        db.query(`SELECT id_pengguna, minat FROM Data_Minat WHERE id_pengguna IN (${ph})`, memberIds),
        db.query(`SELECT id_pengguna, COUNT(*) AS total FROM Data_Pengalaman WHERE id_pengguna IN (${ph}) GROUP BY id_pengguna`, memberIds)
      ]);

      const khlMap = new Map();
      for (const r of allKeahlian) {
        if (!khlMap.has(r.id_pengguna)) khlMap.set(r.id_pengguna, []);
        khlMap.get(r.id_pengguna).push(r.keahlian);
      }

      const mntMap = new Map();
      for (const r of allMinat) {
        if (!mntMap.has(r.id_pengguna)) mntMap.set(r.id_pengguna, []);
        mntMap.get(r.id_pengguna).push(r.minat);
      }

      const expMap = new Map();
      for (const r of allExpCounts) {
        expMap.set(r.id_pengguna, Number(r.total) || 0);
      }

      for (const member of members) {
        const memberKeahlian = khlMap.get(member.id_pengguna) || [];
        const memberMinat = mntMap.get(member.id_pengguna) || [];

        if (keahlian && !memberKeahlian.some(k => k.toLowerCase().includes(keahlian.toLowerCase()))) {
          continue;
        }
        if (minat && !memberMinat.some(m => m.toLowerCase().includes(minat.toLowerCase()))) {
          continue;
        }

        member.keahlian = memberKeahlian;
        member.minat = memberMinat;
        member.total_pengalaman = expMap.get(member.id_pengguna) ?? 0;
        filtered.push(member);
      }
    }

    const totalRecords = filtered.length;
    const totalPages = Math.ceil(totalRecords / parseInt(limit));
    const results = filtered.slice(offset, offset + parseInt(limit));

    return res.json({
      success: true,
      message: 'Pencarian calon anggota berhasil',
      data: results,
      pagination: {
        current_page: parseInt(page),
        per_page: parseInt(limit),
        total_records: totalRecords,
        total_pages: totalPages
      }
    });
  } catch (error) {
    console.error('Error search members:', error);
    return res.status(500).json({ success: false, message: error.message });
  }
});

module.exports = router;
