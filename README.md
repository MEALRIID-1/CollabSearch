# CollabSearch — Plateforme de gestion collaborative

## Structure du projet
```
collabsearch/
├── backend/          ← Serveur Node.js + SQLite
└── flutter/          ← Application Flutter
```

## Démarrage rapide

### 1. Backend (PowerShell)
```powershell
cd collabsearch\backend
npm install
node seed.js          # Crée la base de données avec données de démonstration
node src\index.js     # Lance le serveur sur http://localhost:3000
```

### 2. Flutter (nouvelle fenêtre PowerShell)
```powershell
cd collabsearch\flutter
flutter pub get
flutter run -d chrome         # Navigateur
flutter run -d windows        # Application Windows
```

## Comptes de démonstration
Mot de passe : **password123** pour tous

| Email                        | Rôle         | Poste           |
|------------------------------|--------------|-----------------|
| alice@collabsearch.com       | Admin        | Chef de projet  |
| thomas@collabsearch.com      | Membre       | Dev Backend     |
| sophie@collabsearch.com      | Membre       | Dev Frontend    |
| marc@collabsearch.com        | Membre       | Designer UI/UX  |
| lucas@collabsearch.com       | Membre       | Dev Full Stack  |

## Fonctionnalités
- ✅ Connexion / Inscription / Déconnexion
- ✅ Tableau de bord avec statistiques temps réel
- ✅ Projets : créer, modifier, supprimer, filtrer
- ✅ Tâches : créer, modifier, changer de statut, supprimer, rechercher
- ✅ Réunions : planifier, modifier, supprimer, calendrier mini
- ✅ Documents : liste, statistiques de stockage, télécharger, supprimer
- ✅ Historique : fil d'activité, top membres, résumé
- ✅ Équipe : recherche membres, statistiques individuelles
- ✅ Profil : modifier infos, changer mot de passe, notifications
