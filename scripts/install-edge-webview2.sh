#!/bin/bash
# Installation Microsoft Edge + WebView2 sur Wine
# Basé sur les solutions de la communauté Linux/Wine

set -e

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Installation Microsoft Edge pour WebView2               ║"
echo "║  Solution basée sur Reddit/ArchLinux                      ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

log_info() { echo "ℹ️  $1"; }
log_success() { echo "✅ $1"; }
log_error() { echo "❌ $1"; }

# Étape 1: Configurer Wine en mode Windows 10
log_info "Étape 1: Configuration Wine en mode Windows 10..."
wine reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentVersion /d "10.0" /f 2>/dev/null
wine reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentBuildNumber /d "19045" /f 2>/dev/null
wine reg add "HKLM\\System\\CurrentControlSet\\Control\\Windows" /v CSDVersion /t REG_DWORD /d 0 /f 2>/dev/null
log_success "Wine configuré en Windows 10"

# Étape 2: Télécharger Microsoft Edge pour Windows (standalone installer)
log_info "Étape 2: Téléchargement Microsoft Edge standalone installer..."
EDGE_URL="https://msedge.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/7e5bfbaf-c5c6-4c4e-a7e2-c6a6c8c0c8a8/MicrosoftEdgeEnterpriseX64.msi"
EDGE_INSTALLER="$HOME/Downloads/MicrosoftEdge.msi"

if [ ! -f "$EDGE_INSTALLER" ]; then
    log_info "Téléchargement de Edge..."
    curl -L -o "$EDGE_INSTALLER" "$EDGE_URL" || {
        log_error "Échec du téléchargement"
        log_info "Téléchargez manuellement depuis: https://www.microsoft.com/en-us/edge/business/download"
        exit 1
    }
    log_success "Edge téléchargé"
else
    log_info "Edge déjà téléchargé"
fi

# Étape 3: Installer .NET (requis pour Edge)
log_info "Étape 3: Installation des prérequis (.NET, DLLs)..."
winetricks -q dotnet48 || log_info ".NET déjà installé ou échec"
winetricks -q vcrun2019 || log_info "VCRun déjà installé"

# Étape 4: Installer Microsoft Edge
log_info "Étape 4: Installation Microsoft Edge dans Wine..."
wine msiexec /i "$EDGE_INSTALLER" /qn 2>&1 | tee /tmp/edge-install.log

if [ $? -eq 0 ]; then
    log_success "Edge installé avec succès"
else
    log_error "Erreur lors de l'installation de Edge"
    log_info "Voir les logs: /tmp/edge-install.log"
fi

# Étape 5: Vérifier Edge
log_info "Étape 5: Vérification de l'installation Edge..."
if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/Edge/Application" ] || [ -d "$WINE_PREFIX/drive_c/Program Files/Microsoft/Edge/Application" ]; then
    log_success "Microsoft Edge installé dans Wine"
else
    log_error "Edge non détecté après installation"
fi

# Étape 6: WebView2 devrait maintenant s'installer automatiquement
log_info "Étape 6: Téléchargement WebView2 Runtime..."
WEBVIEW2_URL="https://go.microsoft.com/fwlink/p/?LinkId=2124703"
WEBVIEW2_INSTALLER="$HOME/Downloads/MicrosoftEdgeWebView2RuntimeInstallerX64.exe"

curl -L -o "$WEBVIEW2_INSTALLER" "$WEBVIEW2_URL"
log_success "WebView2 téléchargé"

log_info "Installation WebView2..."
wine "$WEBVIEW2_INSTALLER" /silent /install 2>&1 | tee /tmp/webview2-install.log

echo ""
log_success "Installation terminée!"
echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Prochaines étapes:                                       ║"
echo "║  1. Relancer PAC: open -a 'PAC 2024'                     ║"
echo "║  2. Charger un PDF                                        ║"
echo "║  3. Tester Screen Reader Preview (icône œil)             ║"
echo "║                                                           ║"
echo "║  Si ça ne marche toujours pas, Edge peut prendre         ║"
echo "║  quelques minutes pour initialiser WebView2.             ║"
echo "╚═══════════════════════════════════════════════════════════╝"
