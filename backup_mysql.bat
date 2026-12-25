@echo off

set DB_USER=root

set DB_PASS=200320062024YD

set DB_NAME=shop_db

set BACKUP_DIR=C:\Users\Hp\Pictures\backups

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

for /f %%i in ('powershell -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set DATE=%%i

set BACKUP_FILE=%BACKUP_DIR%\%DB_NAME%_%DATE%.sql

mysqldump -u %DB_USER% -p%DB_PASS% --single-transaction %DB_NAME% > "%BACKUP_FILE%"

if %ERRORLEVEL%==0 (echo Sauvegarde reussie: %BACKUP_FILE%) else (echo Echec de la sauvegarde)

pause

