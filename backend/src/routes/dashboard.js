const express = require('express');
const { getDb } = require('../models/database');
const { authenticate, formatFileSize } = require('../middleware/auth');
const router = express.Router();

router.get('/', authenticate, (req, res) => {
  const db = getDb();
  const today = new Date().toISOString().split('T')[0];
  const weekAgo = new Date(Date.now() - 7 * 86400000).toISOString().split('T')[0];
  const nextWeek = new Date(Date.now() + 7 * 86400000).toISOString().split('T')[0];

  const stats = {
    active_projects: db.prepare("SELECT COUNT(*) as c FROM projects WHERE status='En cours'").get().c,
    tasks_in_progress: db.prepare("SELECT COUNT(*) as c FROM tasks WHERE status='En cours'").get().c,
    tasks_todo: db.prepare("SELECT COUNT(*) as c FROM tasks WHERE status='À faire'").get().c,
    tasks_done: db.prepare("SELECT COUNT(*) as c FROM tasks WHERE status='Terminée'").get().c,
    meetings_this_week: db.prepare('SELECT COUNT(*) as c FROM meetings WHERE date >= ? AND date <= ?').get(today, nextWeek).c,
    active_members: db.prepare("SELECT COUNT(*) as c FROM users WHERE status='En ligne'").get().c,
    total_documents: db.prepare('SELECT COUNT(*) as c FROM documents').get().c,
  };

  const active_projects = db.prepare(`SELECT p.*, (SELECT COUNT(*) FROM tasks WHERE project_id=p.id) as tasks_total, (SELECT COUNT(*) FROM tasks WHERE project_id=p.id AND status='Terminée') as tasks_done FROM projects WHERE p.status='En cours' LIMIT 5`).all().map(p => ({ ...p, progress: p.tasks_total > 0 ? p.tasks_done / p.tasks_total : 0 }));

  const recent_tasks = db.prepare(`SELECT t.*, u.first_name||' '||u.last_name as assignee_name, u.avatar_color, p.name as project_name FROM tasks t LEFT JOIN users u ON t.assignee_id=u.id LEFT JOIN projects p ON t.project_id=p.id ORDER BY t.updated_at DESC LIMIT 8`).all();

  const upcoming_meetings = db.prepare(`SELECT m.*, strftime('%H:%M', m.time) as time FROM meetings m WHERE m.date >= ? ORDER BY m.date ASC, m.time ASC LIMIT 5`).all(today);

  const weekly_activity = db.prepare(`SELECT strftime('%w', created_at) as day, COUNT(*) as created, SUM(CASE WHEN action LIKE '%terminé%' OR action LIKE '%supprimé%' THEN 1 ELSE 0 END) as completed FROM history WHERE created_at >= ? GROUP BY day`).all(weekAgo);

  res.json({ stats, active_projects, recent_tasks, upcoming_meetings, weekly_activity });
});

module.exports = router;
