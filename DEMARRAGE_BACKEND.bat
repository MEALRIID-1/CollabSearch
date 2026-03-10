@echo off
echo ============================================
echo   CollabSearch - Demarrage Backend
echo ============================================
echo.
cd /d "%~dp0backend"
echo Installation des dependances...
call npm install
echo.
echo Creation de la base de donnees...
node seed.js
echo.
echo Demarrage du serveur...
node src\index.js
pause
