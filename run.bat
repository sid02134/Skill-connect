@echo off
echo ========================================
echo   SkillConnect - One Click Launcher
echo ========================================
echo.
echo  Starting all services...
echo.

:: 1. Start Backend Server in a new window
echo [1/3] Starting Backend Server...
start "Backend Server" cmd /k "cd /d %~dp0backend && call venv\Scripts\activate.bat && uvicorn app.main:app --reload --host 0.0.0.0"

:: Wait for backend to start
timeout /t 5 /nobreak >nul

:: 2. Start Cloudflare Tunnel in a new window
echo [2/3] Starting Cloudflare Tunnel...
start "Cloudflare Tunnel" cmd /k "cd /d %~dp0 && cloudflared tunnel --url http://localhost:8000"

:: Wait for tunnel to initialize
timeout /t 8 /nobreak >nul

:: 3. Start Flutter App in a new window
echo [3/3] Starting Flutter App...
start "Flutter App" cmd /k "cd /d %~dp0skillconnect && flutter run"

echo.
echo ========================================
echo   All services started!
echo ========================================
echo.
echo   Backend Server  : http://localhost:8000
echo   Tunnel          : Check "Cloudflare Tunnel" window for public URL
echo   Flutter App     : Running in "Flutter App" window
echo.
echo   IMPORTANT: Keep all windows open!
echo   Close this window when done.
echo ========================================
pause