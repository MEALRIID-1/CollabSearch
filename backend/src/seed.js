require('dotenv').config();
const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const { initializeDatabase, getDb } = require('./src/models/database');

async function seed() {
  initializeDatabase();
  const db = getDb();

  console.log('🌱 Création des données de démonstration...');

  // Clear tables
  ['notifications','history','meeting_participants','meetings','documents','tasks','project_members','projects','users'].forEach(t => db.prepare(`DELETE FROM ${t}`).run());

  const colors = ['#6366F1','#10B981','#F59E0B','#EF4444','#8B5CF6'];
  const hash = await bcrypt.hash('password123', 12);

  const users = [
    { id: uuidv4(), email: 'alice@collabsearch.com', first_name: 'Alice', last_name: 'Martin', job_title: 'Chef de projet', role: 'admin', color: colors[0], skills: JSON.stringify(['Management','Agile','Figma']), phone: '+33 6 12 34 56 78', location: 'Paris, France', bio: 'Chef de projet passionnée avec 8 ans d\'expérience.' },
    { id: uuidv4(), email: 'thomas@collabsearch.com', first_name: 'Thomas', last_name: 'Bernard', job_title: 'Dev Backend', role: 'member', color: colors[1], skills: JSON.stringify(['Node.js','PostgreSQL','Python']), phone: '+33 6 98 76 54 32', location: 'Lyon, France', bio: 'Développeur backend spécialisé APIs.' },
    { id: uuidv4(), email: 'sophie@collabsearch.com', first_name: 'Sophie', last_name: 'Durand', job_title: 'Dev Frontend', role: 'member', color: colors[2], skills: JSON.stringify(['React','Flutter','CSS']), phone: '+33 6 55 44 33 22', location: 'Bordeaux, France', bio: 'Développeuse frontend experte interfaces modernes.' },
    { id: uuidv4(), email: 'marc@collabsearch.com', first_name: 'Marc', last_name: 'Lebrun', job_title: 'Designer UI/UX', role: 'member', color: colors[3], skills: JSON.stringify(['Figma','Illustration','Branding']), phone: '+33 6 11 22 33 44', location: 'Marseille, France', bio: 'Designer créatif, 5 ans d\'expérience UX.' },
    { id: uuidv4(), email: 'lucas@collabsearch.com', first_name: 'Lucas', last_name: 'Petit', job_title: 'Dev Full Stack', role: 'member', color: colors[4], skills: JSON.stringify(['Vue.js','Laravel','Docker']), phone: '+33 6 77 88 99 00', location: 'Toulouse, France', bio: 'Full-stack, aime résoudre des problèmes complexes.' },
  ];

  const ins = db.prepare('INSERT INTO users (id,email,password_hash,first_name,last_name,job_title,role,avatar_color,skills,phone,location,bio) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)');
  users.forEach(u => ins.run(u.id, u.email, hash, u.first_name, u.last_name, u.job_title, u.role, u.color, u.skills, u.phone, u.location, u.bio));

  // Projects
  const projects = [
    { id: uuidv4(), name: 'Application Mobile CollabSearch', description: 'Application iOS et Android pour la gestion d\'équipe en mobilité.', status: 'En cours', color: '#6366F1', deadline: '2025-06-30', owner: users[0].id },
    { id: uuidv4(), name: 'Refonte Site Web', description: 'Refonte complète du site institutionnel avec nouveau design system.', status: 'En cours', color: '#10B981', deadline: '2025-04-15', owner: users[0].id },
    { id: uuidv4(), name: 'API REST v2', description: 'Nouvelle version de l\'API avec authentification améliorée.', status: 'En attente', color: '#F59E0B', deadline: '2025-07-01', owner: users[1].id },
    { id: uuidv4(), name: 'Design System', description: 'Création du design system unifié pour tous les produits.', status: 'Terminé', color: '#8B5CF6', deadline: '2025-02-28', owner: users[3].id },
  ];
  const insP = db.prepare('INSERT INTO projects (id,name,description,status,color,deadline,owner_id) VALUES (?,?,?,?,?,?,?)');
  projects.forEach(p => insP.run(p.id, p.name, p.description, p.status, p.color, p.deadline, p.owner));

  // Project members
  const insM = db.prepare('INSERT OR IGNORE INTO project_members (project_id,user_id,role) VALUES (?,?,?)');
  // P0: all members
  users.forEach((u, i) => insM.run(projects[0].id, u.id, i === 0 ? 'owner' : 'member'));
  // P1: alice, sophie, marc
  [users[0], users[2], users[3]].forEach((u, i) => insM.run(projects[1].id, u.id, i === 0 ? 'owner' : 'member'));
  // P2: thomas, alice
  [users[1], users[0]].forEach((u, i) => insM.run(projects[2].id, u.id, i === 0 ? 'owner' : 'member'));
  // P3: marc, sophie, alice
  [users[3], users[2], users[0]].forEach((u, i) => insM.run(projects[3].id, u.id, i === 0 ? 'owner' : 'member'));

  // Tasks
  const taskData = [
    { title: 'Concevoir la maquette login', desc: 'Créer les wireframes pour la page de connexion', pid: projects[0].id, aid: users[3].id, cid: users[0].id, priority: 'Haute', status: 'Terminee', deadline: '2025-02-20' },
    { title: 'Intégrer l\'authentification JWT', desc: 'Implémenter le système d\'auth côté backend', pid: projects[0].id, aid: users[1].id, cid: users[0].id, priority: 'Critique', status: 'Terminee', deadline: '2025-02-25' },
    { title: 'Développer l\'écran Dashboard', desc: 'Intégrer les graphiques et statistiques temps réel', pid: projects[0].id, aid: users[2].id, cid: users[0].id, priority: 'Haute', status: 'En cours', deadline: '2025-03-15' },
    { title: 'Configurer CI/CD', desc: 'Mettre en place le pipeline de déploiement continu', pid: projects[0].id, aid: users[1].id, cid: users[0].id, priority: 'Moyenne', status: 'En cours', deadline: '2025-03-20' },
    { title: 'Tests unitaires API', desc: 'Écrire les tests pour tous les endpoints REST', pid: projects[0].id, aid: users[1].id, cid: users[0].id, priority: 'Haute', status: 'A faire', deadline: '2025-03-30' },
    { title: 'Refonte page d\'accueil', desc: 'Nouveau design héroïque pour la landing page', pid: projects[1].id, aid: users[3].id, cid: users[0].id, priority: 'Haute', status: 'En cours', deadline: '2025-03-10' },
    { title: 'Optimisation SEO', desc: 'Amélioration du référencement naturel', pid: projects[1].id, aid: users[2].id, cid: users[0].id, priority: 'Moyenne', status: 'A faire', deadline: '2025-04-01' },
    { title: 'Documentation API v2', desc: 'Rédiger la documentation complète des nouveaux endpoints', pid: projects[2].id, aid: users[1].id, cid: users[1].id, priority: 'Haute', status: 'A faire', deadline: '2025-04-15' },
    { title: 'Composer icon library', desc: 'Créer la bibliothèque d\'icônes du design system', pid: projects[3].id, aid: users[3].id, cid: users[3].id, priority: 'Haute', status: 'Terminee', deadline: '2025-02-10' },
    { title: 'Rapport hebdomadaire Q1', desc: 'Synthèse des avancées du premier trimestre', pid: null, aid: users[0].id, cid: users[0].id, priority: 'Basse', status: 'A faire', deadline: '2025-03-31' },
  ];
  const insT = db.prepare('INSERT INTO tasks (id,title,description,project_id,assignee_id,creator_id,priority,status,deadline) VALUES (?,?,?,?,?,?,?,?,?)');
  taskData.forEach(t => insT.run(uuidv4(), t.title, t.desc, t.pid, t.aid, t.cid, t.priority, t.status, t.deadline));

  // Meetings
  const today = new Date(); const fmt = d => d.toISOString().split('T')[0];
  const d1 = new Date(today); d1.setDate(today.getDate() + 1);
  const d2 = new Date(today); d2.setDate(today.getDate() + 3);
  const d3 = new Date(today); d3.setDate(today.getDate() + 5);
  const d4 = new Date(today); d4.setDate(today.getDate() - 2);

  const meetings = [
    { id: uuidv4(), title: 'Daily Stand-up', desc: 'Réunion quotidienne de synchronisation d\'équipe', date: fmt(today), time: '09:00', dur: '30 min', type: 'Recurente', link: 'https://meet.google.com/abc-defg-hij', org: users[0].id },
    { id: uuidv4(), title: 'Sprint Planning S12', desc: 'Planification du sprint 12 - Application Mobile', date: fmt(d1), time: '10:00', dur: '2h', type: 'Sprint', link: 'https://meet.google.com/abc-plan-s12', org: users[0].id },
    { id: uuidv4(), title: 'Review Client - Refonte Web', desc: 'Présentation des maquettes au client', date: fmt(d2), time: '14:00', dur: '1h30', type: 'Client', link: 'https://zoom.us/j/123456789', org: users[0].id },
    { id: uuidv4(), title: 'Rétrospective Sprint 11', desc: 'Analyse du sprint précédent, points d\'amélioration', date: fmt(d3), time: '16:00', dur: '1h', type: 'Sprint', link: 'https://meet.google.com/retro-s11', org: users[0].id },
    { id: uuidv4(), title: 'Formation Docker', desc: 'Session de formation sur les conteneurs Docker', date: fmt(d4), time: '13:00', dur: '3h', type: 'Formation', link: '', org: users[1].id },
  ];
  const insMe = db.prepare('INSERT INTO meetings (id,title,description,meet_date,meet_time,duration,type,meet_link,organizer_id) VALUES (?,?,?,?,?,?,?,?,?)');
  meetings.forEach(m => insMe.run(m.id, m.title, m.desc, m.date, m.time, m.dur, m.type, m.link, m.org));

  // Meeting participants
  const insMp = db.prepare('INSERT OR IGNORE INTO meeting_participants (meeting_id,user_id) VALUES (?,?)');
  users.forEach(u => insMp.run(meetings[0].id, u.id));
  [users[0],users[1],users[2],users[4]].forEach(u => insMp.run(meetings[1].id, u.id));
  [users[0],users[2],users[3]].forEach(u => insMp.run(meetings[2].id, u.id));
  [users[0],users[1],users[2],users[3],users[4]].forEach(u => insMp.run(meetings[3].id, u.id));
  [users[1],users[4]].forEach(u => insMp.run(meetings[4].id, u.id));

  // Documents
  const docs = [
    { name: 'Cahier des charges - App Mobile', orig: 'cahier_charges_app_mobile.pdf', type: 'PDF', size: 2457600, pid: projects[0].id, oid: users[0].id },
    { name: 'Maquettes Figma - Dashboard', orig: 'maquettes_dashboard.fig', type: 'Figma', size: 8912345, pid: projects[0].id, oid: users[3].id },
    { name: 'Spécifications techniques API', orig: 'specs_api_v2.docx', type: 'Word', size: 456789, pid: projects[2].id, oid: users[1].id },
    { name: 'Planning Q1 2025', orig: 'planning_q1_2025.xlsx', type: 'Excel', size: 123456, pid: null, oid: users[0].id },
    { name: 'Design System - Guidelines', orig: 'design_system_v1.pdf', type: 'PDF', size: 5678901, pid: projects[3].id, oid: users[3].id },
    { name: 'Rapport Sprint 11', orig: 'rapport_sprint_11.docx', type: 'Word', size: 234567, pid: projects[0].id, oid: users[0].id },
  ];
  const insD = db.prepare('INSERT INTO documents (id,name,original_name,file_type,file_size,file_path,project_id,owner_id) VALUES (?,?,?,?,?,?,?,?)');
  docs.forEach(d => insD.run(uuidv4(), d.name, d.orig, d.type, d.size, '', d.pid, d.oid));

  // History
  const hEntries = [
    [users[0].id, 'a créé le projet', 'project', projects[0].id, 'Application Mobile CollabSearch'],
    [users[0].id, 'a créé le projet', 'project', projects[1].id, 'Refonte Site Web'],
    [users[1].id, 'a créé le projet', 'project', projects[2].id, 'API REST v2'],
    [users[3].id, 'a terminé le projet', 'project', projects[3].id, 'Design System'],
    [users[2].id, 'a créé la tâche', 'task', '', 'Développer l\'écran Dashboard'],
    [users[1].id, 'a terminé la tâche', 'task', '', 'Intégrer l\'authentification JWT'],
    [users[0].id, 'a planifié la réunion', 'meeting', meetings[1].id, 'Sprint Planning S12'],
    [users[3].id, 'a ajouté le document', 'document', '', 'Maquettes Figma - Dashboard'],
  ];
  const insH = db.prepare('INSERT INTO history (id,user_id,action,entity_type,entity_id,entity_name) VALUES (?,?,?,?,?,?)');
  hEntries.forEach(h => insH.run(uuidv4(), h[0], h[1], h[2], h[3], h[4]));

  // Notifications
  const insN = db.prepare('INSERT INTO notifications (id,user_id,title,message,type) VALUES (?,?,?,?,?)');
  insN.run(uuidv4(), users[0].id, 'Sprint Planning', 'Rappel : Sprint Planning S12 demain à 10h00', 'meeting');
  insN.run(uuidv4(), users[2].id, 'Nouvelle tâche', 'Tâche assignée : "Développer l\'écran Dashboard"', 'task');
  insN.run(uuidv4(), users[1].id, 'Ajout projet', 'Vous avez été ajouté au projet "API REST v2"', 'info');

  console.log('\n✅ Données de démonstration créées !');
  console.log('\n📧 Comptes disponibles (mot de passe: password123)');
  console.log('   alice@collabsearch.com   — Admin / Chef de projet');
  console.log('   thomas@collabsearch.com  — Dev Backend');
  console.log('   sophie@collabsearch.com  — Dev Frontend');
  console.log('   marc@collabsearch.com    — Designer UI/UX');
  console.log('   lucas@collabsearch.com   — Dev Full Stack\n');
  process.exit(0);
}

seed().catch(e => { console.error('❌ Erreur seed:', e); process.exit(1); });
