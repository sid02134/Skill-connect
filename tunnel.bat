@echo off
echo ========================================
echo   Starting Cloudflare Tunnel...
echo ========================================
echo.
echo  Tunnel will connect to localhost:8000
echo  Copy the URL shown below and use it
echo  in api_config.dart if it changes.
echo.
echo ========================================
cloudflared tunnel --url http://localhost:8000
