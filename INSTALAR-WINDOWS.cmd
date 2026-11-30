@echo off
setlocal
cd /d "%~dp0"
echo.
echo === Kajub Classroom Online - Cloudflare ===
where node >nul 2>nul
if errorlevel 1 (
  echo Instala Node.js LTS desde https://nodejs.org/ y vuelve a abrir este archivo.
  pause
  exit /b 1
)
call npm install
if errorlevel 1 goto error
call npx wrangler login
if errorlevel 1 goto error
call npx wrangler deploy
if errorlevel 1 goto error
echo.
echo Escribe una contrasena larga para el profesor. No compartas esta clave con los alumnos.
call npx wrangler secret put TEACHER_PASSWORD
if errorlevel 1 goto error
echo.
echo Instalacion terminada. En Cloudflare, abre Workers ^& Pages ^> kajub-classroom ^> Settings ^> Domains ^& Routes ^> Add ^> Custom Domain.
echo Consulta LEEME.md para conectar tu dominio y probar la sala.
pause
exit /b 0
:error
echo.
echo No se pudo terminar. Revisa el error anterior antes de reintentar.
pause
exit /b 1
