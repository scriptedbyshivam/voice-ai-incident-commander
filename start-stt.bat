@echo off
cd /d %~dp0
if "%DEEPGRAM_API_KEY%"=="" (
  echo [INFO] DEEPGRAM_API_KEY is not set in environment. Set it in .env or environment variables.
)
if "%TRANSCRIPTION_WS_PORT%"=="" set TRANSCRIPTION_WS_PORT=3001
if "%NEXT_PUBLIC_BASE_URL%"=="" set NEXT_PUBLIC_BASE_URL=http://localhost:3000
if "%DATABASE_URL%"=="" set DATABASE_URL=postgresql://postgres:postgres@localhost:5432/incident_commander?schema=public
if "%TTS_PROVIDER%"=="" set TTS_PROVIDER=edge
npx ts-node --project tsconfig.server.json src/server/transcription-server.ts

