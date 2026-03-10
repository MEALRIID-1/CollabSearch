const express = require('express');
const { getDb } = require('../models/database');
const { authenticate, logHistory } = require('../middleware/auth');
const router = express.Router();

function enrichMeeting(m) {
  const db = getDb();
  const participants = db.prepare('SELECT u.id, u.first_name, u.last_name, u.avatar_color, u.job_title FROM meeting_participants mp JOIN users u ON mp.user_id=u.id WHERE mp.meeting_id=?').all(m.id);
  const project = m.project_id ? db.prepare('SELECT id, name FROM projects WHERE id=?').get(m.project_id) : null;
  return { ...m, participants, project };
}

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { from, to } = req.query;
  let q = 'SELECT * FROM meetings WHERE 1=1';
  const params = [];
  if (from) { q += ' AND date >= ?'; params.push(from); }
  if (to) { q += ' AND date <= ?'; params.push(to); }
  q += ' ORDER BY date ASC, time ASC';
  const meetings = db.prepare(q).all(...params);
  res.json(meetings.map(enrichMeeting));
});

router.get('/upcoming', authenticate, (req, res) => {
  const db = getDb();
  const today = new Date().toISOString().split('T')[0];
  const meetings = db.prepare('SELECT * FROM meetings WHERE date >= ? ORDER BY date ASC, time ASC LIMIT 5').all(today);
  res.json(meetings.map(enrichMeeting));
});

router.post('/', authenticate, (req, res) => {
  const db = getDb();
  const { title, date, time, duration, type, description, link, project_id, participant_ids } = req.body;
  if (!title || !date) return res.status(400).json({ error: 'Titre et date requis' });
  const r = db.prepare('INSERT INTO meetings (title, date, time, duration, type, description, link, project_id, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)').run(title, date, time || '09:00', duration || '1h', type || 'Récurrent', description || '', link || '', project_id || null, req.user.id);
  const id = r.lastInsertRowid;
  db.prepare('INSERT OR IGNORE INTO meeting_participants (meeting_id, user_id) VALUES (?, ?)').run(id, req.user.id);
  if (Array.isArray(participant_ids)) {
    for (const uid of participant_ids) {
      if (uid !== req.user.id) db.prepare('INSERT OR IGNORE INTO meeting_participants (meeting_id, user_id) VALUES (?, ?)').run(id, uid);
    }
  }
  logHistory(req.user.id, 'a planifié', 'meeting', id, title);
  const meeting = db.prepare('SELECT * FROM meetings WHERE id=?').get(id);
  res.status(201).json(enrichMeeting(meeting));
});

router.put('/:id', authenticate, (req, res) => {
  const db = getDb();
  const { title, date, time, duration, type, description, link, project_id } = req.body;
  db.prepare('UPDATE meetings SET title=?, date=?, time=?, duration=?, type=?, description=?, link=?, project_id=?, updated_at=CURRENT_TIMESTAMP WHERE id=?').run(title, date, time, duration, type, description || '', link || '', project_id || null, req.params.id);
  logHistory(req.user.id, 'a modifié', 'meeting', req.params.id, title);
  const m = db.prepare('SELECT * FROM meetings WHERE id=?').get(req.params.id);
  res.json(enrichMeeting(m));
});

router.delete('/:id', authenticate, (req, res) => {
  const db = getDb();
  const m = db.prepare('SELECT title FROM meetings WHERE id=?').get(req.params.id);
  if (!m) return res.status(404).json({ error: 'Introuvable' });
  db.prepare('DELETE FROM meetings WHERE id=?').run(req.params.id);
  logHistory(req.user.id, 'a annulé', 'meeting', req.params.id, m.title);
  res.json({ success: true });
});

module.exports = router;
