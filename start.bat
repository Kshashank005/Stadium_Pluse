@echo off
echo Starting StadiumPulse AI...

:: Start Backend
echo Starting FastAPI Backend...
start cmd /k "cd backend && pip install -r requirements.txt && python main.py"

:: Start Frontend
echo Starting Vite Frontend...
start cmd /k "cd frontend && npm install && npm run dev"

echo Both backend and frontend are starting in separate windows.
echo Frontend will be available at http://localhost:5173
echo Backend will be available at http://localhost:8000
