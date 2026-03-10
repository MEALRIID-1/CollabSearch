@echo off
echo ====================================
echo   CollabSearch - Demarrage Backend
echo ====================================
cd /d "%~dp0backend"
echo Installation des dependances...
call npm install
echo.
echo Creation de la base de donnees...
node src/seed.js
echo.
echo Lancement du serveur...
node src/index.js
pause
