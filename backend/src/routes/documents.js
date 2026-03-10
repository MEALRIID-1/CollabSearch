const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');
const { getDb } = require('../models/database');
const { authenticate, logHistory, formatFileSize, getFileType } = require('../middleware/auth');
const router = express.Router();

const uploadDir = process.env.UPLOAD_DIR || './uploads';
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => cb(null, `${uuidv4()}${path.extname(file.originalname)}`)
});
const upload = multer({ storage, limits: { fileSize: 50 * 1024 * 1024 } });

function enrichDoc(d) {
  const db = getDb();
  const owner = db.prepare('SELECT id, first_name, last_name, avatar_color FROM users WHERE id=?').get(d.owner_id);
  const project = d.project_id ? db.prepare('SELECT id, name FROM projects WHERE id=?').get(d.project_id) : null;
  return { ...d, file_size_formatted: formatFileSize(d.file_size), owner, project };
}

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { project_id, file_type, search } = req.query;
  let q = 'SELECT * FROM documents WHERE 1=1';
  const params = [];
  if (project_id) { q += ' AND project_id=?'; params.push(project_id); }
  if (file_type) { q += ' AND file_type=?'; params.push(file_type); }
  if (search) { q += ' AND name LIKE ?'; params.push(`%${search}%`); }
  q += ' ORDER BY created_at DESC';
  res.json(db.prepare(q).all(...params).map(enrichDoc));
});

router.get('/stats', authenticate, (req, res) => {
  const db = getDb();
  const total = db.prepare('SELECT SUM(file_size) as s, COUNT(*) as c FROM documents').get();
  const byType = db.prepare("SELECT file_type, COUNT(*) as count FROM documents GROUP BY file_type").all();
  const stats = { total_size: total.s || 0, total_count: total.c || 0, total_size_formatted: formatFileSize(total.s || 0) };
  for (const t of byType) stats[`${t.file_type.toLowerCase()}_count`] = t.count;
  res.json(stats);
});

router.post('/upload', authenticate, upload.single('file'), (req, res) => {
  if (!req.file) return res.status(400).json({ error: 'Aucun fichier' });
  const db = getDb();
  const { project_id, name } = req.body;
  const fileType = getFileType(req.file.mimetype);
  const docName = name || req.file.originalname;
  const r = db.prepare('INSERT INTO documents (name, file_path, file_size, file_type, mime_type, project_id, owner_id) VALUES (?, ?, ?, ?, ?, ?, ?)').run(docName, req.file.path, req.file.size, fileType, req.file.mimetype, project_id || null, req.user.id);
  logHistory(req.user.id, 'a téléversé', 'document', r.lastInsertRowid, docName);
  const doc = db.prepare('SELECT * FROM documents WHERE id=?').get(r.lastInsertRowid);
  res.status(201).json(enrichDoc(doc));
});

router.get('/:id/download', authenticate, (req, res) => {
  const db = getDb();
  const doc = db.prepare('SELECT * FROM documents WHERE id=?').get(req.params.id);
  if (!doc) return res.status(404).json({ error: 'Introuvable' });
  if (!fs.existsSync(doc.file_path)) return res.status(404).json({ error: 'Fichier manquant' });
  res.download(doc.file_path, doc.name);
});

router.put('/:id', authenticate, (req, res) => {
  const db = getDb();
  const { name, project_id } = req.body;
  db.prepare('UPDATE documents SET name=?, project_id=?, updated_at=CURRENT_TIMESTAMP WHERE id=?').run(name, project_id || null, req.params.id);
  const doc = db.prepare('SELECT * FROM documents WHERE id=?').get(req.params.id);
  res.json(enrichDoc(doc));
});

router.delete('/:id', authenticate, (req, res) => {
  const db = getDb();
  const doc = db.prepare('SELECT * FROM documents WHERE id=?').get(req.params.id);
  if (!doc) return res.status(404).json({ error: 'Introuvable' });
  try { if (fs.existsSync(doc.file_path)) fs.unlinkSync(doc.file_path); } catch {}
  db.prepare('DELETE FROM documents WHERE id=?').run(req.params.id);
  logHistory(req.user.id, 'a supprimé', 'document', req.params.id, doc.name);
  res.json({ success: true });
});

module.exports = router;
