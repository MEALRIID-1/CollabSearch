const jwt = require('jsonwebtoken');
const { getDb } = require('../models/database');

function authenticate(req, res, next) {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) return res.status(401).json({ error: 'Token manquant' });
  const token = auth.slice(7);
  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET || 'secret');
    const db = getDb();
    const user = db.prepare('SELECT * FROM users WHERE id = ?').get(payload.userId);
    if (!user) return res.status(401).json({ error: 'Utilisateur introuvable' });
    req.user = user;
    next();
  } catch {
    return res.status(401).json({ error: 'Token invalide' });
  }
}

function logHistory(userId, action, entityType, entityId, entityName) {
  try {
    const db = getDb();
    db.prepare('INSERT INTO history (user_id, action, entity_type, entity_id, entity_name) VALUES (?, ?, ?, ?, ?)').run(userId, action, entityType, entityId, entityName);
  } catch (e) { console.error('History log error:', e); }
}

function formatFileSize(bytes) {
  if (bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

function getFileType(mime) {
  if (mime.includes('pdf')) return 'PDF';
  if (mime.includes('word') || mime.includes('document')) return 'Word';
  if (mime.includes('excel') || mime.includes('spreadsheet') || mime.includes('csv')) return 'Excel';
  if (mime.includes('image')) return 'Image';
  if (mime.includes('figma') || mime.includes('fig')) return 'Figma';
  return 'Autre';
}

module.exports = { authenticate, logHistory, formatFileSize, getFileType };
