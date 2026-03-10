const express = require('express');
const bcrypt = require('bcryptjs');
const { getDb } = require('../models/database');
const { authenticate } = require('../middleware/auth');
const router = express.Router();

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { search } = req.query;
  let q = 'SELECT id, email, first_name, last_name, job_title, role, avatar_color, status, phone, location, bio, skills, created_at FROM users WHERE 1=1';
  const params = [];
  if (search) { q += ' AND (first_name LIKE ? OR last_name LIKE ? OR email LIKE ? OR job_title LIKE ?)'; params.push(...[`%${search}%`,`%${search}%`,`%${search}%`,`%${search}%`]); }
  const users = db.prepare(q).all(...params);
  const result = users.map(u => {
    u.skills = JSON.parse(u.skills || '[]');
    const tasks_assigned = db.prepare('SELECT COUNT(*) as c FROM tasks WHERE assignee_id=?').get(u.id).c;
    const tasks_completed = db.prepare("SELECT COUNT(*) as c FROM tasks WHERE assignee_id=? AND status='Terminée'").get(u.id).c;
    return { ...u, tasks_assigned, tasks_completed };
  });
  res.json(result);
});

router.get('/me/stats', authenticate, (req, res) => {
  const db = getDb();
  const uid = req.user.id;
  const projects_count = db.prepare('SELECT COUNT(*) as c FROM project_members WHERE user_id=?').get(uid).c;
  const tasks_total = db.prepare('SELECT COUNT(*) as c FROM tasks WHERE assignee_id=?').get(uid).c;
  const tasks_completed = db.prepare("SELECT COUNT(*) as c FROM tasks WHERE assignee_id=? AND status='Terminée'").get(uid).c;
  const success_rate = tasks_total > 0 ? Math.round((tasks_completed / tasks_total) * 100) : 0;
  res.json({ projects_count, tasks_total, tasks_completed, success_rate });
});

router.get('/:id', authenticate, (req, res) => {
  const db = getDb();
  const u = db.prepare('SELECT id, email, first_name, last_name, job_title, role, avatar_color, status, phone, location, bio, skills FROM users WHERE id=?').get(req.params.id);
  if (!u) return res.status(404).json({ error: 'Introuvable' });
  u.skills = JSON.parse(u.skills || '[]');
  res.json(u);
});

router.put('/me', authenticate, (req, res) => {
  const db = getDb();
  const { first_name, last_name, job_title, phone, location, bio, skills, notification_settings, status } = req.body;
  db.prepare('UPDATE users SET first_name=?, last_name=?, job_title=?, phone=?, location=?, bio=?, skills=?, notification_settings=?, status=COALESCE(?, status), updated_at=CURRENT_TIMESTAMP WHERE id=?').run(first_name || req.user.first_name, last_name || req.user.last_name, job_title ?? req.user.job_title, phone ?? req.user.phone, location ?? req.user.location, bio ?? req.user.bio, JSON.stringify(skills || JSON.parse(req.user.skills || '[]')), JSON.stringify(notification_settings || JSON.parse(req.user.notification_settings || '{}')), status || null, req.user.id);
  const u = db.prepare('SELECT id, email, first_name, last_name, job_title, role, avatar_color, status, phone, location, bio, skills, notification_settings FROM users WHERE id=?').get(req.user.id);
  u.skills = JSON.parse(u.skills || '[]');
  u.notification_settings = JSON.parse(u.notification_settings || '{}');
  res.json(u);
});

router.post('/me/change-password', authenticate, async (req, res) => {
  const db = getDb();
  const { old_password, new_password } = req.body;
  const user = db.prepare('SELECT * FROM users WHERE id=?').get(req.user.id);
  const valid = await bcrypt.compare(old_password, user.password_hash);
  if (!valid) return res.status(401).json({ error: 'Ancien mot de passe incorrect' });
  const hash = await bcrypt.hash(new_password, 12);
  db.prepare('UPDATE users SET password_hash=? WHERE id=?').run(hash, req.user.id);
  res.json({ success: true });
});

module.exports = router;
