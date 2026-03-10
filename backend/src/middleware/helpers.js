const { v4: uuidv4 } = require('uuid');
const { getDb } = require('../models/database');

function logHistory(userId, action, entityType, entityId, entityName) {
  try {
    getDb().prepare('INSERT INTO history (id,action,entity_type,entity_id,entity_name,user_id) VALUES (?,?,?,?,?,?)')
      .run(uuidv4(), action, entityType, entityId || '', entityName || '', userId);
  } catch (e) { /* ignore */ }
}

function notify(userId, title, message, type = 'info') {
  try {
    getDb().prepare('INSERT INTO notifications (id,user_id,title,message,type) VALUES (?,?,?,?,?)')
      .run(uuidv4(), userId, title, message, type);
  } catch (e) { /* ignore */ }
}

function fmtSize(bytes) {
  if (!bytes) return '0 B';
  const u = ['B','KB','MB','GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(1024));
  return `${(bytes / Math.pow(1024, i)).toFixed(1)} ${u[i]}`;
}

function getFileType(filename) {
  const ext = (filename.split('.').pop() || '').toLowerCase();
  const m = { pdf:'PDF', doc:'Word', docx:'Word', xls:'Excel', xlsx:'Excel',
               ppt:'PowerPoint', pptx:'PowerPoint', fig:'Figma', png:'Image',
               jpg:'Image', jpeg:'Image', gif:'Image', zip:'Archive', txt:'Texte' };
  return m[ext] || ext.toUpperCase() || 'Fichier';
}

module.exports = { logHistory, notify, fmtSize, getFileType };
