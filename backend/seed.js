require('dotenv').config();
const bcrypt = require('bcryptjs');
const { getDb } = require('./src/models/database');

const db = getDb();

async function seed() {
  console.log('🌱 Seeding CollabSearch database...');

  const colors = ['#6366F1', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#3B82F6', '#EC4899'];
  const users = [
    { email: 'alice@collabsearch.com', first_name: 'Alice', last_name: 'Martin', job_title: 'Chef de projet', role: 'admin', color: '#6366F1', skills: ['Gestion de projet', 'Agile', 'Communication'], status: 'En ligne' },
    { email: 'thomas@collabsearch.com', first_name: 'Thomas', last_name: 'Bernard', job_title: 'Dev Backend', role: 'member', color: '#10B981', skills: ['Node.js', 'Python', 'PostgreSQL'], status: 'En ligne' },
    { email: 'sophie@collabsearch.com', first_name: 'Sophie', last_name: 'Dubois', job_title: 'Dev Frontend', role: 'member', color: '#F59E0B', skills: ['React', 'Flutter', 'CSS'], status: 'Occupé' },
    { email: 'marc@collabsearch.com', first_name: 'Marc', last_name: 'Laurent', job_title: 'Designer UI/UX', role: 'member', color: '#EC4899', skills: ['Figma', 'Adobe XD', 'Prototypage'], status: 'Absent' },
    { email: 'lucas@collabsearch.com', first_name: 'Lucas', last_name: 'Petit', job_title: 'Dev Full Stack', role: 'member', color: '#8B5CF6', skills: ['React', 'Node.js', 'DevOps'], status: 'En ligne' },
  ];

  const hash = await bcrypt.hash('password123', 12);
  const userIds = [];
  for (const u of users) {
    try {
      const r = db.prepare('INSERT OR REPLACE INTO users (email, password_hash, first_name, last_name, job_title, role, avatar_color, status, skills, phone, location, bio) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)').run(u.email, hash, u.first_name, u.last_name, u.job_title, u.role, u.color, u.status, JSON.stringify(u.skills), '+33 6 00 00 00 0' + userIds.length, 'Paris, France', `${u.job_title} passionné(e) chez CollabSearch.`);
      userIds.push(r.lastInsertRowid);
    } catch (e) {
      const existing = db.prepare('SELECT id FROM users WHERE email=?').get(u.email);
      if (existing) userIds.push(existing.id);
    }
  }

  const projects = [
    { name: 'Application Mobile CollabSearch', description: 'Développement de l\'app mobile Flutter', status: 'En cours', color: '#6366F1', deadline: '2025-06-30' },
    { name: 'Refonte du Dashboard', description: 'Amélioration des visualisations de données', status: 'En cours', color: '#10B981', deadline: '2025-04-15' },
    { name: 'API REST v2', description: 'Migration vers la nouvelle architecture API', status: 'En attente', color: '#F59E0B', deadline: '2025-07-01' },
    { name: 'Design System', description: 'Création d\'une bibliothèque de composants UI', status: 'Terminé', color: '#EC4899', deadline: '2025-02-28' },
  ];

  const projIds = [];
  for (const p of projects) {
    const r = db.prepare('INSERT INTO projects (name, description, status, color, deadline, owner_id) VALUES (?, ?, ?, ?, ?, ?)').run(p.name, p.description, p.status, p.color, p.deadline, userIds[0]);
    projIds.push(r.lastInsertRowid);
    for (const uid of userIds.slice(0, 3)) db.prepare('INSERT OR IGNORE INTO project_members (project_id, user_id) VALUES (?, ?)').run(r.lastInsertRowid, uid);
  }

  const tasks = [
    { title: 'Concevoir l\'écran de connexion', status: 'Terminée', priority: 'Haute', proj: 0, assign: 3 },
    { title: 'Implémenter l\'API d\'authentification', status: 'Terminée', priority: 'Critique', proj: 2, assign: 1 },
    { title: 'Développer la navigation principale', status: 'En cours', priority: 'Haute', proj: 0, assign: 2 },
    { title: 'Intégrer les graphiques du dashboard', status: 'En cours', priority: 'Moyenne', proj: 1, assign: 2 },
    { title: 'Tests unitaires backend', status: 'À faire', priority: 'Haute', proj: 2, assign: 1 },
    { title: 'Documenter les endpoints API', status: 'À faire', priority: 'Basse', proj: 2, assign: 4 },
    { title: 'Optimiser les requêtes SQL', status: 'À faire', priority: 'Moyenne', proj: 1, assign: 1 },
    { title: 'Créer les maquettes v2', status: 'En cours', priority: 'Haute', proj: 1, assign: 3 },
    { title: 'Revue de code PR #42', status: 'À faire', priority: 'Basse', proj: 0, assign: 4 },
    { title: 'Déploiement en production', status: 'À faire', priority: 'Critique', proj: 2, assign: 0 },
  ];

  for (const t of tasks) {
    const deadline = new Date(Date.now() + (Math.random() * 30 + 5) * 86400000).toISOString().split('T')[0];
    db.prepare('INSERT INTO tasks (title, description, status, priority, project_id, assignee_id, deadline, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?)').run(t.title, 'Description de la tâche : ' + t.title, t.status, t.priority, projIds[t.proj] || null, userIds[t.assign] || userIds[0], deadline, userIds[0]);
  }

  // Recalculate progress for each project
  for (const pid of projIds) {
    const total = db.prepare('SELECT COUNT(*) as c FROM tasks WHERE project_id=?').get(pid).c;
    const done = db.prepare("SELECT COUNT(*) as c FROM tasks WHERE project_id=? AND status='Terminée'").get(pid).c;
    db.prepare('UPDATE projects SET progress=? WHERE id=?').run(total > 0 ? done/total : 0, pid);
  }

  const today = new Date().toISOString().split('T')[0];
  const meetings = [
    { title: 'Daily Stand-up', date: today, time: '09:00', type: 'Récurrent', duration: '30 min' },
    { title: 'Sprint Review S12', date: today, time: '14:00', type: 'Sprint', duration: '1h30' },
    { title: 'Revue client — Dashboard', date: new Date(Date.now() + 86400000).toISOString().split('T')[0], time: '10:00', type: 'Client', duration: '1h' },
    { title: 'Planning Sprint S13', date: new Date(Date.now() + 2*86400000).toISOString().split('T')[0], time: '09:30', type: 'Planning', duration: '2h' },
    { title: 'Réunion design system', date: new Date(Date.now() + 3*86400000).toISOString().split('T')[0], time: '15:00', type: 'Récurrent', duration: '1h' },
  ];

  for (const m of meetings) {
    const r = db.prepare('INSERT INTO meetings (title, date, time, type, duration, created_by) VALUES (?, ?, ?, ?, ?, ?)').run(m.title, m.date, m.time, m.type, m.duration, userIds[0]);
    for (const uid of userIds.slice(0, 4)) db.prepare('INSERT OR IGNORE INTO meeting_participants (meeting_id, user_id) VALUES (?, ?)').run(r.lastInsertRowid, uid);
  }

  // History
  const historyItems = [
    [userIds[0], 'a créé', 'project', projIds[0], 'Application Mobile CollabSearch'],
    [userIds[1], 'a créé', 'task', 1, 'Implémenter l\'API d\'authentification'],
    [userIds[2], 'a mis à jour', 'task', 3, 'Développer la navigation principale'],
    [userIds[3], 'a téléversé', 'document', 1, 'Maquettes_v1.fig'],
    [userIds[0], 'a planifié', 'meeting', 1, 'Daily Stand-up'],
    [userIds[4], 'a terminé', 'task', 2, 'Concevoir l\'écran de connexion'],
    [userIds[1], 'a créé', 'project', projIds[2], 'API REST v2'],
    [userIds[2], 'a mis à jour', 'project', projIds[1], 'Refonte du Dashboard'],
  ];

  for (const h of historyItems) {
    db.prepare('INSERT INTO history (user_id, action, entity_type, entity_id, entity_name) VALUES (?, ?, ?, ?, ?)').run(...h);
  }

  console.log('✅ Seed terminé !');
  console.log('');
  console.log('Comptes de démonstration (mot de passe : password123) :');
  for (const u of users) console.log(`  → ${u.email}`);
  console.log('');
}

seed().catch(console.error);
