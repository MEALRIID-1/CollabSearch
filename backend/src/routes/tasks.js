const express = require('express');
const { getDb } = require('../models/database');
const { authenticate, logHistory } = require('../middleware/auth');
const router = express.Router();

function enrichTask(t) {
  const db = getDb();
  const assignee = t.assignee_id ? db.prepare('SELECT id, first_name, last_name, avatar_color FROM users WHERE id=?').get(t.assignee_id) : null;
  const project = t.project_id ? db.prepare('SELECT id, name, color FROM projects WHERE id=?').get(t.project_id) : null;
  return { ...t, assignee, project };
}

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const { status, priority, project_id, assignee_id, search } = req.query;
  let q = 'SELECT * FROM tasks WHERE 1=1';
  const params = [];
  if (status && status !== 'Toutes') { q += ' AND status=?'; params.push(status); }
  if (priority) { q += ' AND priority=?'; params.push(priority); }
  if (project_id) { q += ' AND project_id=?'; params.push(project_id); }
  if (assignee_id) { q += ' AND assignee_id=?'; params.push(assignee_id); }
  if (search) { q += ' AND title LIKE ?'; params.push(`%${search}%`); }
  q += ' ORDER BY created_at DESC';
  const tasks = db.prepare(q).all(...params);
  res.json(tasks.map(enrichTask));
});

router.post('/', authenticate, (req, res) => {
  const db = getDb();
  const { title, description, status, priority, project_id, assignee_id, deadline } = req.body;
  if (!title) return res.status(400).json({ error: 'Titre requis' });
  const r = db.prepare('INSERT INTO tasks (title, description, status, priority, project_id, assignee_id, deadline, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?)').run(title, description || '', status || 'À faire', priority || 'Moyenne', project_id || null, assignee_id || null, deadline || '', req.user.id);
  // Update project progress
  if (project_id) updateProjectProgress(project_id);
  logHistory(req.user.id, 'a créé', 'task', r.lastInsertRowid, title);
  const task = db.prepare('SELECT * FROM tasks WHERE id=?').get(r.lastInsertRowid);
  res.status(201).json(enrichTask(task));
});

router.put('/:id', authenticate, (req, res) => {
  const db = getDb();
  const { title, description, status, priority, project_id, assignee_id, deadline } = req.body;
  db.prepare('UPDATE tasks SET title=?, description=?, status=?, priority=?, project_id=?, assignee_id=?, deadline=?, updated_at=CURRENT_TIMESTAMP WHERE id=?').run(title, description || '', status, priority, project_id || null, assignee_id || null, deadline || '', req.params.id);
  if (project_id) updateProjectProgress(project_id);
  logHistory(req.user.id, 'a modifié', 'task', req.params.id, title);
  const task = db.prepare('SELECT * FROM tasks WHERE id=?').get(req.params.id);
  res.json(enrichTask(task));
});

router.patch('/:id/status', authenticate, (req, res) => {
  const db = getDb();
  const { status } = req.body;
  const task = db.prepare('SELECT * FROM tasks WHERE id=?').get(req.params.id);
  if (!task) return res.status(404).json({ error: 'Tâche introuvable' });
  db.prepare('UPDATE tasks SET status=?, updated_at=CURRENT_TIMESTAMP WHERE id=?').run(status, req.params.id);
  if (task.project_id) updateProjectProgress(task.project_id);
  logHistory(req.user.id, 'a mis à jour', 'task', req.params.id, task.title);
  const updated = db.prepare('SELECT * FROM tasks WHERE id=?').get(req.params.id);
  res.json(enrichTask(updated));
});

router.delete('/:id', authenticate, (req, res) => {
  const db = getDb();
  const t = db.prepare('SELECT * FROM tasks WHERE id=?').get(req.params.id);
  if (!t) return res.status(404).json({ error: 'Introuvable' });
  db.prepare('DELETE FROM tasks WHERE id=?').run(req.params.id);
  if (t.project_id) updateProjectProgress(t.project_id);
  logHistory(req.user.id, 'a supprimé', 'task', req.params.id, t.title);
  res.json({ success: true });
});

function updateProjectProgress(projectId) {
  const db = getDb();
  const total = db.prepare('SELECT COUNT(*) as c FROM tasks WHERE project_id=?').get(projectId).c;
  const done = db.prepare("SELECT COUNT(*) as c FROM tasks WHERE project_id=? AND status='Terminée'").get(projectId).c;
  const progress = total > 0 ? done / total : 0;
  db.prepare('UPDATE projects SET progress=? WHERE id=?').run(progress, projectId);
}

module.exports = router;
