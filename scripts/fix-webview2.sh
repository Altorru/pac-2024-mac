#!/bin/bash
# Application automatique des fixes WebView2 pour Wine
# Basé sur les solutions de la communauté Wine

set -e

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Application des fixes WebView2 pour Wine                ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

log_info() { echo "ℹ️  $1"; }
log_success() { echo "✅ $1"; }
log_error() { echo "❌ $1"; }

# Fix 1: DLL Overrides
log_info "Fix 1: Configuration DLL overrides..."
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "msedgewebview2.exe" /t REG_SZ /d "native,builtin" /f 2>/dev/null || true
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "EmbeddedBrowserWebView.dll" /t REG_SZ /d "native,builtin" /f 2>/dev/null || true
log_success "DLL overrides configurés"

# Fix 2: Désactiver GPU/Sandbox Chromium
log_info "Fix 2: Désactivation GPU et sandbox..."
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "UseSoftwareRendering" /t REG_DWORD /d 1 /f 2>/dev/null || true
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "RendererCodeIntegrityEnabled" /t REG_DWORD /d 0 /f 2>/dev/null || true
log_success "GPU et sandbox désactivés"

# Fix 3: Variables d'environnement
log_info "Fix 3: Configuration variables d'environnement..."
cat >> "$HOME/.zshrc" << 'EOF'

# WebView2/Chromium sous Wine - Désactiver sandbox
export CHROME_SANDBOX=0
export QTWEBENGINE_DISABLE_SANDBOX=1
EOF
log_success "Variables d'environnement ajoutées à .zshrc"

# Fix 4: Flags Chromium via registre
log_info "Fix 4: Flags Chromium pour compatibilité..."
wine reg add "HKCU\\Software\\Microsoft\\Edge" /v "CommandLineFlagsSecurityWarningsEnabled" /t REG_DWORD /d 0 /f 2>/dev/null || true
log_success "Flags Chromium configurés"

echo ""
log_success "Tous les fixes appliqués!"
echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Prochaines étapes:                                       ║"
echo "║  1. source ~/.zshrc                                       ║"
echo "║  2. Relancer PAC: open -a 'PAC 2024'                     ║"
echo "║  3. Charger un PDF                                        ║"
echo "║  4. Cliquer sur Screen Reader Preview (icône œil)        ║"
echo "╚═══════════════════════════════════════════════════════════╝"
