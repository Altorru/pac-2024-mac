#!/bin/bash
# Créer un script de lancement pour msedgewebview2.exe avec arguments agressifs

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
WEBVIEW_DIR="$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/109.0.1518.140"

if [ -f "$WEBVIEW_DIR/msedgewebview2.exe.bak" ]; then
    echo "Création script wrapper pour msedgewebview2.exe..."
    
    # Créer un batch script Windows qui lance avec les bons arguments
    cat > "$WEBVIEW_DIR/msedgewebview2-wrapper.bat" << 'EOF'
@echo off
REM Wrapper pour msedgewebview2.exe avec arguments anti-crash

set ARGS=--disable-gpu
set ARGS=%ARGS% --disable-software-rasterizer
set ARGS=%ARGS% --no-sandbox
set ARGS=%ARGS% --disable-setuid-sandbox
set ARGS=%ARGS% --disable-dev-shm-usage
set ARGS=%ARGS% --single-process
set ARGS=%ARGS% --no-zygote
set ARGS=%ARGS% --in-process-gpu
set ARGS=%ARGS% --disable-accelerated-2d-canvas
set ARGS=%ARGS% --disable-gpu-compositing
set ARGS=%ARGS% --disable-features=VizDisplayCompositor,AudioServiceOutOfProcess,IsolateOrigins,SitePerProcess
set ARGS=%ARGS% --disable-background-networking
set ARGS=%ARGS% --disable-breakpad
set ARGS=%ARGS% --disable-crash-reporter
set ARGS=%ARGS% --disable-extensions
set ARGS=%ARGS% --disable-sync
set ARGS=%ARGS% --metrics-recording-only
set ARGS=%ARGS% --no-first-run
set ARGS=%ARGS% --safebrowsing-disable-auto-update

start "" "msedgewebview2.exe.bak" %ARGS% %*
EOF

    echo "✅ Wrapper créé: $WEBVIEW_DIR/msedgewebview2-wrapper.bat"
    
    # Créer aussi un fichier de configuration Chromium
    USER_DATA_DIR="$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/EdgeWebView"
    mkdir -p "$USER_DATA_DIR/User Data/Default"
    
    cat > "$USER_DATA_DIR/User Data/Local State" << 'EOF'
{
   "background_mode": {
      "enabled": false
   },
   "gpu": {
      "disabled": true
   },
   "hardware_acceleration_mode": {
      "enabled": false
   }
}
EOF

    echo "✅ Configuration Chromium créée"
    
    # Créer Preferences
    cat > "$USER_DATA_DIR/User Data/Default/Preferences" << 'EOF'
{
   "browser": {
      "check_default_browser": false
   },
   "distribution": {
      "skip_first_run_ui": true
   },
   "profile": {
      "default_content_setting_values": {
         "geolocation": 2
      }
   }
}
EOF

    echo "✅ Préférences Chromium créées"
    echo ""
    echo "Les fichiers suivants ont été créés:"
    echo "  - msedgewebview2-wrapper.bat"
    echo "  - User Data/Local State"
    echo "  - User Data/Default/Preferences"
    echo ""
    echo "Relancez PAC et testez!"
else
    echo "❌ Backup de msedgewebview2.exe introuvable"
    echo "Lancez d'abord: ./scripts/fix-chromium-crash.sh"
fi
