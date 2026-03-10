const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { getDb } = require('../models/database');
const { authenticate } = require('../middleware/auth');
const router = express.Router();

router.post('/register', async (req, res) => {
  try {
    const { email, password, first_name, last_name, job_title } = req.body;
    if (!email || !password || !first_name || !last_name) return res.status(400).json({ error: 'Champs requis manquants' });
    const db = getDb();
    const existing = db.prepare('SELECT id FROM users WHERE email = ?').get(email);
    if (existing) return res.status(409).json({ error: 'Email déjà utilisé' });
    const hash = await bcrypt.hash(password, 12);
    const colors = ['#6366F1', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#3B82F6', '#EC4899'];
    const color = colors[Math.floor(Math.random() * colors.length)];
    const result = db.prepare('INSERT INTO users (email, password_hash, first_name, last_name, job_title, avatar_color) VALUES (?, ?, ?, ?, ?, ?)').run(email, hash, first_name, last_name, job_title || '', color);
    const token = jwt.sign({ userId: result.lastInsertRowid }, process.env.JWT_SECRET || 'secret', { expiresIn: '7d' });
    const user = db.prepare('SELECT id, email, first_name, last_name, job_title, role, avatar_color, status, phone, location, bio, skills, notification_settings, created_at FROM users WHERE id = ?').get(result.lastInsertRowid);
    user.skills = JSON.parse(user.skills || '[]');
    user.notification_settings = JSON.parse(user.notification_settings || '{}');
    res.status(201).json({ token, user });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) return res.status(400).json({ error: 'Email et mot de passe requis' });
    const db = getDb();
    const user = db.prepare('SELECT * FROM users WHERE email = ?').get(email);
    if (!user) return res.status(401).json({ error: 'Email ou mot de passe incorrect' });
    const valid = await bcrypt.compare(password, user.password_hash);
    if (!valid) return res.status(401).json({ error: 'Email ou mot de passe incorrect' });
    const token = jwt.sign({ userId: user.id }, process.env.JWT_SECRET || 'secret', { expiresIn: '7d' });
    const { password_hash, ...safeUser } = user;
    safeUser.skills = JSON.parse(safeUser.skills || '[]');
    safeUser.notification_settings = JSON.parse(safeUser.notification_settings || '{}');
    res.json({ token, user: safeUser });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

router.get('/me', authenticate, (req, res) => {
  const { password_hash, ...user } = req.user;
  user.skills = JSON.parse(user.skills || '[]');
  user.notification_settings = JSON.parse(user.notification_settings || '{}');
  res.json(user);
});

module.exports = router;
