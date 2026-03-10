const express = require('express');
const { getDb } = require('../models/database');
const { authenticate, logHistory } = require('../middleware/auth');
const router = express.Router();

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { status, search } = req.query;
  let q = `SELECT p.*, u.first_name, u.last_name,
    (SELECT COUNT(*) FROM tasks WHERE project_id=p.id) as tasks_total,
    (SELECT COUNT(*) FROM tasks WHERE project_id=p.id AND status='Terminée') as tasks_done
    FROM projects p LEFT JOIN users u ON p.owner_id=u.id WHERE 1=1`;
  const params = [];
  if (status && status !== 'Tous') { q += ' AND p.status = ?'; params.push(status); }
  if (search) { q += ' AND (p.name LIKE ? OR p.description LIKE ?)'; params.push(`%${search}%`, `%${search}%`); }
  q += ' ORDER BY p.created_at DESC';
  const projects = db.prepare(q).all(...params);
  const result = projects.map(p => {
    const members = db.prepare('SELECT u.id, u.first_name, u.last_name, u.avatar_color, u.job_title FROM project_members pm JOIN users u ON pm.user_id=u.id WHERE pm.project_id=?').all(p.id);
    const progress = p.tasks_total > 0 ? p.tasks_done / p.tasks_total : 0;
    return { ...p, members, progress };
  });
  res.json(result);
});

router.get('/:id', authenticate, (req, res) => {
  const db = getDb();
  const p = db.prepare('SELECT * FROM projects WHERE id=?').get(req.params.id);
  if (!p) return res.status(404).json({ error: 'Projet introuvable' });
  const members = db.prepare('SELECT u.id, u.first_name, u.last_name, u.avatar_color, u.job_title FROM project_members pm JOIN users u ON pm.user_id=u.id WHERE pm.project_id=?').all(p.id);
  const tasks_total = db.prepare('SELECT COUNT(*) as c FROM tasks WHERE project_id=?').get(p.id).c;
  const tasks_done = db.prepare("SELECT COUNT(*) as c FROM tasks WHERE project_id=? AND status='Terminée'").get(p.id).c;
  const progress = tasks_total > 0 ? tasks_done / tasks_total : 0;
  res.json({ ...p, members, tasks_total, tasks_done, progress });
});

router.post('/', authenticate, (req, res) => {
  const db = getDb();
  const { name, description, status, color, deadline } = req.body;
  if (!name) return res.status(400).json({ error: 'Nom requis' });
  const r = db.prepare('INSERT INTO projects (name, description, status, color, deadline, owner_id) VALUES (?, ?, ?, ?, ?, ?)').run(name, description || '', status || 'En attente', color || '#6366F1', deadline || '', req.user.id);
  db.prepare('INSERT INTO project_members (project_id, user_id) VALUES (?, ?)').run(r.lastInsertRowid, req.user.id);
  logHistory(req.user.id, 'a créé', 'project', r.lastInsertRowid, name);
  const project = db.prepare('SELECT * FROM projects WHERE id=?').get(r.lastInsertRowid);
  res.status(201).json({ ...project, members: [], tasks_total: 0, tasks_done: 0, progress: 0 });
});

router.put('/:id', authenticate, (req, res) => {
  const db = getDb();
  const { name, description, status, color, deadline } = req.body;
  db.prepare('UPDATE projects SET name=?, description=?, status=?, color=?, deadline=?, updated_at=CURRENT_TIMESTAMP WHERE id=?').run(name, description || '', status, color, deadline || '', req.params.id);
  logHistory(req.user.id, 'a modifié', 'project', req.params.id, name);
  const p = db.prepare('SELECT * FROM projects WHERE id=?').get(req.params.id);
  const members = db.prepare('SELECT u.id, u.first_name, u.last_name, u.avatar_color FROM project_members pm JOIN users u ON pm.user_id=u.id WHERE pm.project_id=?').all(p.id);
  res.json({ ...p, members });
});

router.delete('/:id', authenticate, (req, res) => {
  const db = getDb();
  const p = db.prepare('SELECT name FROM projects WHERE id=?').get(req.params.id);
  if (!p) return res.status(404).json({ error: 'Introuvable' });
  db.prepare('DELETE FROM projects WHERE id=?').run(req.params.id);
  logHistory(req.user.id, 'a supprimé', 'project', req.params.id, p.name);
  res.json({ success: true });
});

router.post('/:id/members/:userId', authenticate, (req, res) => {
  const db = getDb();
  try {
    db.prepare('INSERT INTO project_members (project_id, user_id) VALUES (?, ?)').run(req.params.id, req.params.userId);
    res.json({ success: true });
  } catch { res.status(409).json({ error: 'Déjà membre' }); }
});

router.delete('/:id/members/:userId', authenticate, (req, res) => {
  const db = getDb();
  db.prepare('DELETE FROM project_members WHERE project_id=? AND user_id=?').run(req.params.id, req.params.userId);
  res.json({ success: true });
});

module.exports = router;
