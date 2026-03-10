@echo off
echo ============================================
echo   CollabSearch - Demarrage Flutter
echo ============================================
echo.
cd /d "%~dp0flutter"
echo Installation des packages Flutter...
call flutter pub get
echo.
echo Lancement de l'application...
flutter run -d chrome
pause
