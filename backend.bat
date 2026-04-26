@echo off
echo ========================================
echo   Starting Backend Server...
echo ========================================
cd backend
call venv\Scripts\activate.bat
uvicorn app.main:app --reload --host 0.0.0.0