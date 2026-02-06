#!/bin/bash
# Script pour tester différentes approches WebView2 sous Wine
# Basé sur https://appdb.winehq.org/objectManager.php?sClass=application&iId=20379

set -e

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔════════════════════════════════════════════════════════════╗"
echo "║  Test WebView2 sous Wine - Approches alternatives         ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Fonction de logging
log_info() {
    echo "ℹ️  $1"
}

log_success() {
    echo "✅ $1"
}

log_error() {
    echo "❌ $1"
}

log_warn() {
    echo "⚠️  $1"
}

# Vérifier l'installation actuelle
check_current_webview2() {
    log_info "Vérification WebView2 actuel..."
    
    if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" ]; then
        VERSION=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" | grep -E "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$" | head -n 1)
        if [ -n "$VERSION" ]; then
            log_success "WebView2 $VERSION installé"
            return 0
        fi
    fi
    
    log_warn "WebView2 non détecté"
    return 1
}

# Approche 1: Winetricks edge
install_edge_winetricks() {
    log_info "Approche 1: Installation Microsoft Edge via winetricks..."
    
    # Vérifier si winetricks supporte edge
    if winetricks list-all 2>&1 | grep -q "edge"; then
        log_info "Tentative: winetricks edge"
        winetricks edge
        return $?
    else
        log_warn "winetricks ne supporte pas 'edge' directement"
        return 1
    fi
}

# Approche 2: DLLs overrides pour WebView2
configure_dll_overrides() {
    log_info "Approche 2: Configuration DLL overrides pour WebView2..."
    
    # DLLs critiques pour WebView2/Chromium
    DLLS=(
        "msedgewebview2.exe"
        "EmbeddedBrowserWebView.dll"
        "api-ms-win-core-winrt-l1-1-0"
        "api-ms-win-core-winrt-string-l1-1-0"
    )
    
    for DLL in "${DLLS[@]}"; do
        log_info "Configuring: $DLL"
        wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "$DLL" /t REG_SZ /d "native,builtin" /f 2>/dev/null || true
    done
    
    log_success "DLL overrides configurés"
}

# Approche 3: Variables d'environnement Chromium
configure_chromium_env() {
    log_info "Approche 3: Variables d'environnement pour Chromium..."
    
    cat >> "$WINE_PREFIX/user.reg" << 'EOF'

[Software\\Microsoft\\EdgeWebView]
"BrowserExecutableFolder"="C:\\Program Files (x86)\\Microsoft\\EdgeWebView\\Application\\144.0.3719.93"
"AllowSingleSignOnUsingOSPrimaryAccount"=dword:00000001

EOF
    
    log_success "Variables d'environnement Chromium configurées"
}

# Approche 4: Forcer mode logiciel (sans GPU)
force_software_rendering() {
    log_info "Approche 4: Forcer le rendu logiciel (désactiver GPU)..."
    
    # Variables pour désactiver l'accélération GPU dans Chromium
    wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "UseSoftwareRendering" /t REG_DWORD /d 1 /f 2>/dev/null
    wine reg add "HKCU\\Software\\Chromium\\CommandLineFlagSecurityWarningsEnabled" /v "disable-gpu" /t REG_DWORD /d 0 /f 2>/dev/null
    
    log_success "Rendu logiciel activé"
}

# Approche 5: Désactiver sandbox Chromium
disable_chromium_sandbox() {
    log_info "Approche 5: Désactiver sandbox Chromium..."
    
    wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "RendererCodeIntegrityEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
    wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "SitePerProcess" /t REG_DWORD /d 0 /f 2>/dev/null
    
    # Variables d'environnement
    export CHROME_SANDBOX=0
    export QTWEBENGINE_DISABLE_SANDBOX=1
    
    log_success "Sandbox désactivé"
}

# Menu principal
show_menu() {
    echo ""
    echo "Choisissez une approche:"
    echo "1. Vérifier installation actuelle"
    echo "2. Installer Edge via winetricks"
    echo "3. Configurer DLL overrides"
    echo "4. Configurer variables Chromium"
    echo "5. Forcer rendu logiciel (sans GPU)"
    echo "6. Désactiver sandbox Chromium"
    echo "7. TOUT ESSAYER (approches 3-6)"
    echo "8. Test Screen Reader Preview dans PAC"
    echo "9. Quitter"
    echo ""
    read -p "Votre choix: " choice
    
    case $choice in
        1) check_current_webview2 ;;
        2) install_edge_winetricks ;;
        3) configure_dll_overrides ;;
        4) configure_chromium_env ;;
        5) force_software_rendering ;;
        6) disable_chromium_sandbox ;;
        7)
            log_info "Application de toutes les configurations..."
            configure_dll_overrides
            configure_chromium_env
            force_software_rendering
            disable_chromium_sandbox
            log_success "Toutes les configurations appliquées!"
            log_info "Relancez PAC et testez Screen Reader Preview"
            ;;
        8)
            log_info "Lancement de PAC..."
            open -a "PAC 2024"
            log_info "Ouvrez un PDF et cliquez sur Screen Reader Preview (icône œil)"
            ;;
        9)
            log_info "Au revoir!"
            exit 0
            ;;
        *)
            log_error "Choix invalide"
            ;;
    esac
}

# Boucle principale
while true; do
    show_menu
    echo ""
    read -p "Appuyez sur Entrée pour continuer..."
done
