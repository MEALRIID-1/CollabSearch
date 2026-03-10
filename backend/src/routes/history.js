const express = require('express');
const { getDb } = require('../models/database');
const { authenticate } = require('../middleware/auth');
const router = express.Router();

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { entity_type, limit = 50 } = req.query;
  let q = `SELECT h.*, u.first_name, u.last_name, u.avatar_color FROM history h LEFT JOIN users u ON h.user_id=u.id WHERE 1=1`;
  const params = [];
  if (entity_type) { q += ' AND h.entity_type=?'; params.push(entity_type); }
  q += ` ORDER BY h.created_at DESC LIMIT ${parseInt(limit)}`;
  res.json(db.prepare(q).all(...params));
});

router.get('/stats', authenticate, (req, res) => {
  const db = getDb();
  const entity_stats = db.prepare('SELECT entity_type, COUNT(*) as count FROM history GROUP BY entity_type ORDER BY count DESC').all();
  const top_members = db.prepare(`SELECT u.id, u.first_name, u.last_name, u.avatar_color, COUNT(*) as action_count FROM history h JOIN users u ON h.user_id=u.id GROUP BY u.id ORDER BY action_count DESC LIMIT 5`).all();
  res.json({ entity_stats, top_members });
});

router.get('/notifications', authenticate, (req, res) => {
  const db = getDb();
  const notifs = db.prepare('SELECT * FROM notifications WHERE user_id=? ORDER BY created_at DESC LIMIT 20').all(req.user.id);
  res.json(notifs);
});

router.put('/notifications/:id/read', authenticate, (req, res) => {
  const db = getDb();
  db.prepare('UPDATE notifications SET read=1 WHERE id=? AND user_id=?').run(req.params.id, req.user.id);
  res.json({ success: true });
});

router.put('/notifications/read-all', authenticate, (req, res) => {
  const db = getDb();
  db.prepare('UPDATE notifications SET read=1 WHERE user_id=?').run(req.user.id);
  res.json({ success: true });
});

module.exports = router;
