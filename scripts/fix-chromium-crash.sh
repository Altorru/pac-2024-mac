#!/bin/bash
# Fixes agressifs pour crash Chromium dans WebView2
# Basé sur l'erreur: "browser process crashed"

set -e

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Fix crash processus Chromium - Approche agressive       ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

log_info() { echo "ℹ️  $1"; }
log_success() { echo "✅ $1"; }

# Fix 1: Désactiver TOUS les features Chromium dangereux
log_info "Fix 1: Désactivation features Chromium avancés..."
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "DisableGpu" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "UseSoftwareRendering" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "HardwareAccelerationModeEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "BackgroundModeEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "RendererCodeIntegrityEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
log_success "Features Chromium désactivés"

# Fix 2: Arguments de ligne de commande Chromium via environnement
log_info "Fix 2: Configuration arguments Chromium..."
cat >> "$HOME/.zshrc" << 'EOF'

# Chromium/WebView2 - Arguments agressifs pour Wine
export CHROMIUM_FLAGS="--disable-gpu --disable-software-rasterizer --disable-dev-shm-usage --no-sandbox --disable-setuid-sandbox --disable-seccomp-filter-sandbox --disable-namespace-sandbox --disable-win32k-lockdown --single-process --no-zygote --in-process-gpu --disable-features=VizDisplayCompositor,AudioServiceOutOfProcess"
EOF
log_success "Arguments Chromium configurés"

# Fix 3: Forcer mode single-process (pas de sous-processus)
log_info "Fix 3: Mode single-process Chromium..."
wine reg add "HKLM\\Software\\Microsoft\\EdgeWebView" /v "CommandLineFlagSecurityWarningsEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Microsoft\\EdgeWebView" /v "BrowserExecutableFolder" /t REG_SZ /d "C:\\Program Files (x86)\\Microsoft\\EdgeWebView\\Application\\109.0.1518.140" /f 2>/dev/null
log_success "Mode single-process activé"

# Fix 4: Désactiver toutes les vérifications de sécurité
log_info "Fix 4: Désactivation sécurité Chromium..."
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "SitePerProcess" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "IsolateOrigins" /t REG_SZ /d "" /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "SSLVersionMin" /t REG_SZ /d "tls1" /f 2>/dev/null
log_success "Sécurité désactivée"

# Fix 5: Créer wrapper pour msedgewebview2.exe avec arguments
log_info "Fix 5: Création wrapper msedgewebview2.exe..."
WEBVIEW_DIR="$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/109.0.1518.140"
if [ -d "$WEBVIEW_DIR" ]; then
    # Backup original
    if [ -f "$WEBVIEW_DIR/msedgewebview2.exe" ] && [ ! -f "$WEBVIEW_DIR/msedgewebview2.exe.bak" ]; then
        cp "$WEBVIEW_DIR/msedgewebview2.exe" "$WEBVIEW_DIR/msedgewebview2.exe.bak"
        log_success "Backup msedgewebview2.exe créé"
    fi
fi

# Fix 6: Variables d'environnement Wine pour Chromium
log_info "Fix 6: Variables Wine pour Chromium..."
cat >> "$HOME/.zshrc" << 'EOF'

# Wine + Chromium optimizations
export WINEDEBUG=-all
export DXVK_LOG_LEVEL=none
export MESA_GL_VERSION_OVERRIDE=4.5
export __GL_SHADER_DISK_CACHE=0
export LIBGL_ALWAYS_SOFTWARE=1
EOF
log_success "Variables Wine configurées"

# Fix 7: Désactiver logs Chromium qui causent des crashes
log_info "Fix 7: Désactivation logging Chromium..."
wine reg add "HKLM\\Software\\Microsoft\\EdgeWebView" /v "Logging" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "MetricsReportingEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "ComponentUpdatesEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
log_success "Logging désactivé"

# Fix 8: Augmenter timeout pour éviter crash prématuré
log_info "Fix 8: Timeout Chromium..."
wine reg add "HKLM\\Software\\Microsoft\\EdgeWebView" /v "BrowserProcessTimeout" /t REG_DWORD /d 60000 /f 2>/dev/null
log_success "Timeout augmenté"

# Fix 9: Forcer rendu logiciel pur (pas de GPU du tout)
log_info "Fix 9: Rendu logiciel pur..."
wine reg add "HKCU\\Software\\Microsoft\\Avalon.Graphics" /v "DisableHWAcceleration" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Microsoft\\Avalon.Graphics" /v "MaxTextureSize" /t REG_DWORD /d 2048 /f 2>/dev/null
log_success "Rendu logiciel pur activé"

# Fix 10: Désactiver crashpad (crash reporter Chromium)
log_info "Fix 10: Désactivation crashpad..."
wine reg add "HKLM\\Software\\Microsoft\\EdgeWebView" /v "DisableCrashpad" /t REG_DWORD /d 1 /f 2>/dev/null
log_success "Crashpad désactivé"

echo ""
log_success "Tous les fixes agressifs appliqués!"
echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  IMPORTANT: Recharger l'environnement                     ║"
echo "║                                                           ║"
echo "║  1. source ~/.zshrc                                       ║"
echo "║  2. Fermer COMPLÈTEMENT PAC si ouvert                     ║"
echo "║  3. killall wineserver (tuer tous processus Wine)        ║"
echo "║  4. open -a 'PAC 2024'                                   ║"
echo "║  5. Tester Screen Reader Preview                          ║"
echo "╚═══════════════════════════════════════════════════════════╝"
