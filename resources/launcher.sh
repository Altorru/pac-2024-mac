#!/bin/bash
# Launcher pour PAC 2024 sur macOS
# Ce script télécharge PAC depuis le site officiel et le lance via Wine

set -e

# ═══════════════════════════════════════════════════════════
# INITIALISATION DE L'ENVIRONNEMENT
# ═══════════════════════════════════════════════════════════

# Initialiser le PATH avec les emplacements Homebrew standards
if [ -d "/opt/homebrew/bin" ]; then
    # Apple Silicon
    export PATH="/opt/homebrew/bin:$PATH"
elif [ -d "/usr/local/bin" ]; then
    # Intel
    export PATH="/usr/local/bin:$PATH"
fi

# Ajouter aussi le PATH utilisateur
export PATH="$HOME/.local/bin:$PATH"

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Chemins
APP_SUPPORT="$HOME/Library/Application Support/PAC2024"
WINE_PREFIX="$APP_SUPPORT/wine-prefix"
PAC_DIR="$APP_SUPPORT/PAC"
PAC_EXE="$PAC_DIR/PAC.exe"
WINE_BIN="$APP_SUPPORT/wine/bin/wine"
WINE_DIR="$APP_SUPPORT/wine"

# URL de téléchargement officielle
PAC_DOWNLOAD_URL="https://pac.pdf-accessibility.org/_Resources/Persistent/1/e/a/d/1eadc9e5427cf1ff0d6b8de042e848aecac91dc7/PAC_24.4.4.0.zip"
PAC_VERSION="24.4.4.0"
PAC_YEAR="2024"

# Fonction d'affichage
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Fonction pour afficher une notification macOS
notify() {
    osascript -e "display notification \"$2\" with title \"PAC 2024\" subtitle \"$1\""
}

# Vérifier si Homebrew est installé
check_homebrew() {
    # Chemins possibles de Homebrew
    BREW_PATHS=(
        "/opt/homebrew/bin/brew"  # Apple Silicon
        "/usr/local/bin/brew"      # Intel
        "$HOME/.homebrew/bin/brew" # Installation custom
    )
    
    # Vérifier si brew est dans le PATH
    if command -v brew &> /dev/null; then
        return 0
    fi
    
    # Vérifier les chemins standards
    for brew_path in "${BREW_PATHS[@]}"; do
        if [ -f "$brew_path" ]; then
            # Ajouter au PATH pour cette session
            export PATH="$(dirname "$brew_path"):$PATH"
            log_info "Homebrew trouvé : $brew_path"
            return 0
        fi
    done
    
    # Homebrew non trouvé
    log_error "Homebrew n'est pas installé"
    
    # Proposer l'installation
    result=$(osascript -e 'display dialog "PAC 2024 nécessite Homebrew pour fonctionner.\n\nVoulez-vous l'"'"'installer maintenant ?\n\nCela ouvrira votre navigateur." buttons {"Annuler", "Installer Homebrew"} default button "Installer Homebrew"' 2>/dev/null || echo "Button returned:Annuler")
    
    if [[ "$result" == *"Installer Homebrew"* ]]; then
        open "https://brew.sh"
    fi
    
    exit 1
}

# Retirer la quarantaine de Wine si bloqué par Gatekeeper
remove_wine_quarantine() {
    local wine_app="/Applications/Wine Stable.app"
    if [ -d "$wine_app" ]; then
        log_info "Vérification de Wine Stable.app..."
        # Essayer sans sudo d'abord
        if xattr -rd com.apple.quarantine "$wine_app" 2>/dev/null; then
            log_success "Wine Stable autorisé"
        else
            log_info "Wine Stable déjà autorisé ou pas de quarantaine"
        fi
    fi
}

# Installer Wine si nécessaire
install_wine() {
    # Chercher Wine dans plusieurs emplacements
    local wine_locations=(
        "$WINE_BIN"
        "$(brew --prefix 2>/dev/null)/bin/wine"
        "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine"
        "/opt/homebrew/bin/wine"
        "/usr/local/bin/wine"
    )
    
    # Vérifier si Wine existe déjà
    for wine_loc in "${wine_locations[@]}"; do
        if [ -f "$wine_loc" ] && [ -x "$wine_loc" ]; then
            log_info "Wine trouvé : $wine_loc"
            WINE_BIN="$wine_loc"
            
            # Créer le lien si nécessaire
            mkdir -p "$(dirname "$APP_SUPPORT/wine/bin/wine")"
            if [ ! -f "$APP_SUPPORT/wine/bin/wine" ]; then
                ln -sf "$wine_loc" "$APP_SUPPORT/wine/bin/wine"
            fi
            
            # Retirer la quarantaine si nécessaire
            remove_wine_quarantine
            return 0
        fi
    done
    
    # Wine non trouvé, installer
    log_info "Installation de Wine (première utilisation)..."
    notify "Installation" "Téléchargement de Wine..."
    
    # Créer le dossier
    mkdir -p "$APP_SUPPORT/wine/bin"
    
    # Vérifier l'architecture
    if [ "$(uname -m)" = "arm64" ]; then
        log_info "Détection Apple Silicon - Installation de Wine via Homebrew..."
        log_info "Cela peut prendre plusieurs minutes..."
        
        # Installer Wine Stable
        if ! brew list wine-stable &> /dev/null; then
            log_info "Installation de Wine Stable..."
            if brew install --cask wine-stable; then
                log_success "Wine Stable installé avec succès"
                
                # Retirer immédiatement la quarantaine
                remove_wine_quarantine
            else
                log_error "Échec de l'installation via Homebrew"
                osascript -e 'display alert "Installation Wine" message "L'"'"'installation automatique a échoué.\n\nVeuillez installer Wine manuellement:\n1. Ouvrez Terminal\n2. Exécutez: brew install --cask wine-stable\n\nOu téléchargez depuis https://wiki.winehq.org/MacOS" buttons {"OK"}'
                exit 1
            fi
        fi
        
        # Retirer la quarantaine si Wine existe déjà
        remove_wine_quarantine
        
        # Chercher l'emplacement de Wine après installation
        for wine_loc in "${wine_locations[@]}"; do
            if [ -f "$wine_loc" ] && [ -x "$wine_loc" ]; then
                ln -sf "$wine_loc" "$WINE_BIN"
                log_success "Wine installé : $wine_loc"
                return 0
            fi
        done
    else
        log_info "Détection Intel - Installation de Wine..."
        log_info "Cela peut prendre plusieurs minutes..."
        
        if ! brew list wine-stable &> /dev/null; then
            if brew install --cask wine-stable; then
                log_success "Wine Stable installé avec succès"
                
                # Retirer immédiatement la quarantaine
                remove_wine_quarantine
            else
                log_error "Échec de l'installation via Homebrew"
                osascript -e 'display alert "Installation Wine" message "L'"'"'installation automatique a échoué.\n\nVeuillez installer Wine manuellement:\n1. Ouvrez Terminal\n2. Exécutez: brew install --cask wine-stable\n\nOu téléchargez depuis https://wiki.winehq.org/MacOS" buttons {"OK"}'
                exit 1
            fi
        fi
        
        # Retirer la quarantaine si Wine existe déjà
        remove_wine_quarantine
        
        # Lien vers Wine
        local brew_wine="$(brew --prefix)/bin/wine"
        if [ -f "$brew_wine" ]; then
            ln -sf "$brew_wine" "$WINE_BIN"
            log_success "Wine installé"
            return 0
        fi
    fi
    
    # Vérifier que Wine est maintenant disponible
    if [ ! -f "$WINE_BIN" ] || [ ! -x "$WINE_BIN" ]; then
        log_error "Wine n'a pas été trouvé après l'installation"
        
        # Dernière tentative : chercher dans tous les emplacements
        for wine_loc in "${wine_locations[@]}"; do
            if [ -f "$wine_loc" ] && [ -x "$wine_loc" ]; then
                ln -sf "$wine_loc" "$WINE_BIN"
                log_success "Wine trouvé : $wine_loc"
                return 0
            fi
        done
        
        osascript -e 'display alert "Erreur Wine" message "Wine a été installé mais n'"'"'a pas pu être trouvé.\n\nEmplacements vérifiés:\n- /opt/homebrew/bin/wine\n- /usr/local/bin/wine\n- /Applications/Wine Stable.app\n\nVeuillez réessayer ou installer Wine manuellement." buttons {"OK"}'
        exit 1
    fi
}

# Télécharger PAC depuis le site officiel
download_pac() {
    if [ ! -f "$PAC_EXE" ]; then
        log_info "Téléchargement de PAC $PAC_VERSION ($PAC_YEAR) depuis le site officiel..."
        notify "Téléchargement" "Téléchargement de PAC $PAC_YEAR..."
        
        mkdir -p "$PAC_DIR"
        
        # Télécharger le ZIP de PAC 2024
        local temp_zip="$APP_SUPPORT/pac_temp.zip"
        
        if command -v curl &> /dev/null; then
            curl -L -o "$temp_zip" "$PAC_DOWNLOAD_URL" --progress-bar || {
                log_error "Échec du téléchargement"
                exit 1
            }
        elif command -v wget &> /dev/null; then
            wget -O "$temp_zip" "$PAC_DOWNLOAD_URL" || {
                log_error "Échec du téléchargement"
                exit 1
            }
        else
            log_error "Ni curl ni wget n'est disponible"
            exit 1
        fi
        
        # Extraire
        log_info "Extraction de PAC..."
        unzip -q "$temp_zip" -d "$PAC_DIR"
        rm "$temp_zip"
        
        # Vérifier que l'exe existe
        if [ ! -f "$PAC_EXE" ]; then
            log_error "PAC.exe introuvable après extraction"
            log_info "Recherche de l'exécutable..."
            PAC_EXE=$(find "$PAC_DIR" -name "PAC.exe" -type f | head -n 1)
            if [ -z "$PAC_EXE" ] || [ ! -f "$PAC_EXE" ]; then
                log_error "Impossible de trouver PAC.exe"
                exit 1
            fi
        fi
        
        log_success "PAC téléchargé avec succès"
    fi
}

# Installer WebView2 Runtime et ses dépendances
install_webview2() {
    log_info "Installation de Microsoft Edge WebView2 Runtime et dépendances..."
    
    export WINEPREFIX="$WINE_PREFIX"
    export WINEARCH=win64
    
    # Installer d'abord les dépendances Visual C++ Redistributables
    log_info "Installation des Visual C++ Redistributables (requis pour WebView2)..."
    if command -v winetricks &> /dev/null; then
        WINETRICKS_BIN="winetricks"
    else
        WINETRICKS_BIN="$WINE_DIR/bin/winetricks"
    fi
    
    # Installer vcrun2019 (inclut vcrun2015, 2017, 2019, 2022)
    log_info "Installation de Visual C++ 2015-2022 Redistributable..."
    WINEDEBUG=-all "$WINETRICKS_BIN" -q vcrun2019 2>&1 | grep -E "(Installing|Executing|Finished)" || true
    
    # Configurer les DLL overrides nécessaires pour WebView2
    log_info "Configuration des bibliothèques Windows pour WebView2..."
    "$WINE_BIN" reg add "HKCU\\Software\\Wine\\DllOverrides" /v "d3d11" /t REG_SZ /d "native,builtin" /f > /dev/null 2>&1
    "$WINE_BIN" reg add "HKCU\\Software\\Wine\\DllOverrides" /v "dxgi" /t REG_SZ /d "native,builtin" /f > /dev/null 2>&1
    "$WINE_BIN" reg add "HKCU\\Software\\Wine\\DllOverrides" /v "d3dcompiler_47" /t REG_SZ /d "native,builtin" /f > /dev/null 2>&1
    
    # URL de téléchargement officielle Microsoft
    WEBVIEW2_URL="https://go.microsoft.com/fwlink/p/?LinkId=2124703"
    WEBVIEW2_INSTALLER="$APP_SUPPORT/MicrosoftEdgeWebview2Setup.exe"
    
    # Vérifier si WebView2 est déjà installé
    if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" ]; then
        log_info "WebView2 déjà installé, vérification de la version..."
        WEBVIEW2_VERSION=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" | grep -E "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$" | head -n 1)
        if [ -n "$WEBVIEW2_VERSION" ]; then
            log_success "WebView2 version $WEBVIEW2_VERSION détecté"
            return 0
        fi
    fi
    
    # Télécharger WebView2
    log_info "Téléchargement de WebView2 Runtime..."
    if command -v curl &> /dev/null; then
        curl -L -o "$WEBVIEW2_INSTALLER" "$WEBVIEW2_URL" --progress-bar || {
            log_error "Échec du téléchargement"
            return 1
        }
    else
        log_error "curl n'est pas disponible"
        return 1
    fi
    
    # Installer WebView2 via Wine
    log_info "Installation de WebView2 (cela peut prendre 2-3 minutes)..."
    log_info "Des fenêtres d'installation peuvent apparaître brièvement"
    
    "$WINE_BIN" "$WEBVIEW2_INSTALLER" /silent /install 2>&1 | grep -v "fixme:" || {
        log_warn "L'installation a peut-être échoué"
        log_info "Essayons une installation interactive..."
        "$WINE_BIN" "$WEBVIEW2_INSTALLER" 2>&1 | grep -v "fixme:"
    }
    
    # Attendre que l'installation se termine
    sleep 5
    
    # Vérifier l'installation
    if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" ]; then
        WEBVIEW2_VERSION=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" | grep -E "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$" | head -n 1)
        if [ -n "$WEBVIEW2_VERSION" ]; then
            log_success "WebView2 version $WEBVIEW2_VERSION installé avec succès"
            rm -f "$WEBVIEW2_INSTALLER"
            return 0
        fi
    fi
    
    log_warn "WebView2 peut ne pas être installé correctement"
    log_info "Vérifiez dans PAC si Screen Reader Preview fonctionne"
    return 1
}

# Configurer Wine prefix
setup_wine_prefix() {
    export WINEPREFIX="$WINE_PREFIX"
    export WINEARCH=win64
    
    if [ ! -d "$WINE_PREFIX" ]; then
        log_info "Configuration de l'environnement Wine..."
        log_info "Cela peut prendre quelques minutes..."
        
        # Initialiser le prefix
        log_info "Initialisation du Wine prefix..."
        "$WINE_BIN" wineboot --init 2>&1 | grep -v "fixme:" | grep -v "err:ole:" || true
        
        log_info "Installation de .NET Framework..."
        log_info "PAC nécessite .NET Framework 4.8 pour fonctionner"
        
        # Vérifier si winetricks est disponible
        if ! command -v winetricks &> /dev/null; then
            log_warn "winetricks n'est pas installé"
            log_info "Installation de winetricks..."
            brew install winetricks 2>&1 | tail -5 || {
                log_error "Impossible d'installer winetricks"
                log_info "Vous pouvez l'installer manuellement avec: brew install winetricks"
                log_info "PAC tentera de fonctionner avec Mono (peut être instable)"
            }
        fi
        
        # Installer .NET Framework si winetricks est disponible
        if command -v winetricks &> /dev/null; then
            log_info "Installation de .NET Framework 4.8 (cela peut prendre 5-10 minutes)..."
            WINEPREFIX="$WINE_PREFIX" winetricks -q dotnet48 corefonts 2>&1 | tail -10 || {
                log_warn "Installation de .NET Framework échouée"
                log_info "PAC utilisera Mono à la place (peut être instable)"
            }
            
            log_info "Installation de DirectX et composants pour WebView2..."
            WINEPREFIX="$WINE_PREFIX" winetricks -q d3dcompiler_47 dxvk 2>&1 | tail -5 || {
                log_warn "Installation des composants DirectX a échoué (non critique)"
            }
            
            # Installer Visual C++ Runtime
            log_info "Installation de Visual C++ Runtime..."
            WINEPREFIX="$WINE_PREFIX" winetricks -q vcrun2019 2>&1 | tail -5 || true
        fi
        
        # Installer WebView2 directement
        echo
        install_webview2 || log_warn "Continuez quand même - WebView2 peut être installé plus tard"
        echo
        
        log_success "Environnement Wine configuré"
    else
        log_info "Wine prefix déjà configuré"
        
        # Vérifier si .NET est installé
        if [ ! -d "$WINE_PREFIX/drive_c/windows/Microsoft.NET/Framework/v4.0.30319" ]; then
            log_warn ".NET Framework ne semble pas installé"
            log_info "PAC risque de ne pas fonctionner correctement"
            log_info "Pour réinstaller : rm -rf '$WINE_PREFIX' puis relancez l'app"
        fi
        
        # Vérifier si WebView2 est installé et afficher un avertissement au premier lancement
        WARNING_FILE="$APP_SUPPORT/.webview2-warning-shown"
        if [ ! -f "$WARNING_FILE" ]; then
            log_warn "════════════════════════════════════════════════════════════════"
            log_warn "⚠️  LIMITATION CONNUE : Screen Reader Preview"
            log_warn "════════════════════════════════════════════════════════════════"
            log_warn ""
            log_warn "Screen Reader Preview utilise WebView2 (Chromium) qui NE"
            log_warn "FONCTIONNE PAS sous Wine/macOS. L'application crashera si"
            log_warn "vous essayez de l'utiliser."
            log_warn ""
            log_warn "✅ Solutions alternatives :"
            log_warn "   • Exporter le rapport HTML (File → Export Report)"
            log_warn "   • Utiliser Logical Structure, Tags, Reading Order"
            log_warn ""
            log_warn "Toutes les autres fonctionnalités fonctionnent parfaitement."
            log_warn ""
            log_warn "Documentation : docs/WEBVIEW2-LIMITATIONS.md"
            log_warn "════════════════════════════════════════════════════════════════"
            log_warn ""
            
            # Marquer l'avertissement comme affiché
            touch "$WARNING_FILE"
            
            # Attendre 5 secondes pour que l'utilisateur lise
            sleep 5
        fi
    fi
}

# Lancer PAC
launch_pac() {
    log_info "Lancement de PAC 2024..."
    
    # Vérifier que PAC.exe existe
    if [ ! -f "$PAC_EXE" ]; then
        log_error "PAC.exe introuvable : $PAC_EXE"
        log_info "Contenu du dossier PAC :"
        ls -la "$PAC_DIR" 2>/dev/null || echo "  Dossier PAC inexistant"
        exit 1
    fi
    
    # Vérifier que Wine fonctionne
    log_info "Test de Wine..."
    if ! "$WINE_BIN" --version &>/dev/null; then
        log_error "Wine ne répond pas"
        exit 1
    fi
    log_info "Wine version : $("$WINE_BIN" --version)"
    
    export WINEPREFIX="$WINE_PREFIX"
    export WINEARCH=win64
    
    # Masquer les messages Wine non critiques (sauf en mode debug)
    if [ "${DEBUG_MODE:-0}" != "1" ]; then
        export WINEDEBUG=-all,err-all,fixme-all
    fi
    
    # Variables d'environnement pour WebView2
    # Désactiver l'accélération GPU qui peut causer des problèmes sous Wine
    export WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS="--disable-gpu --disable-software-rasterizer --disable-dev-shm-usage --no-sandbox"
    export WEBVIEW2_USER_DATA_FOLDER="$WINE_PREFIX/drive_c/users/$USER/AppData/Local/PAC2024/WebView2"
    
    # Définir le répertoire de travail
    PAC_WORK_DIR=$(dirname "$PAC_EXE")
    
    log_info "Répertoire de travail : $PAC_WORK_DIR"
    log_info "Exécutable : $PAC_EXE"
    
    # Lancer PAC en arrière-plan et capturer son PID
    cd "$PAC_WORK_DIR"
    
    # Lancer Wine avec plus de logs pour debug
    log_info "Démarrage de PAC via Wine..."
    "$WINE_BIN" "$PAC_EXE" "$@" &
    PAC_PID=$!
    
    log_success "Processus Wine lancé (PID: $PAC_PID)"
    log_info "Initialisation de PAC en cours (cela peut prendre 10-15 secondes)..."
    
    # Attendre que PAC démarre
    sleep 10
    
    # Vérifier que le processus est toujours actif
    if ! kill -0 $PAC_PID 2>/dev/null; then
        log_error "Le processus Wine s'est arrêté"
        log_error "PAC n'a pas réussi à démarrer"
        log_info ""
        log_info "Causes possibles :"
        log_info "  • PAC nécessite .NET Framework"
        log_info "  • Composants Windows manquants dans Wine"
        log_info "  • Incompatibilité avec cette version de Wine"
        log_info ""
        log_info "Pour réinitialiser complètement :"
        log_info "  rm -rf ~/Library/Application\\ Support/PAC2024"
        exit 1
    fi
    
    log_success "PAC devrait apparaître dans quelques instants..."
    
    # Retourner le PID pour le suivi
    echo $PAC_PID
}

# Vérifier les mises à jour
check_updates() {
    # Créer le répertoire APP_SUPPORT s'il n'existe pas
    mkdir -p "$APP_SUPPORT"
    
    # Vérifier la version locale
    local version_file="$APP_SUPPORT/version.txt"
    local current_version=""
    
    if [ -f "$version_file" ]; then
        current_version=$(cat "$version_file")
    fi
    
    # Comparer avec la version attendue
    if [ "$current_version" != "$PAC_VERSION" ]; then
        log_info "Nouvelle version disponible : $PAC_VERSION"
        
        # Supprimer l'ancienne version
        if [ -d "$PAC_DIR" ]; then
            log_info "Suppression de l'ancienne version..."
            rm -rf "$PAC_DIR"
        fi
        
        # Sauvegarder la nouvelle version
        echo "$PAC_VERSION" > "$version_file"
    fi
}

# Gestion des arguments
show_help() {
    cat << EOF
PAC 2024 Launcher pour macOS

Usage: $0 [OPTIONS] [FICHIER.pdf]

Options:
  -h, --help            Afficher cette aide
  -v, --version         Afficher la version
  --debug               Activer les messages de debug Wine
  --reset               Réinitialiser l'installation complète
  --reset-wine          Réinitialiser uniquement Wine prefix (conserve PAC)
  --install-webview2    Installer Microsoft Edge WebView2 (Screen Reader Preview)
  --diagnose-webview2   Diagnostic WebView2
  --html-preview        Ouvrir le dernier export HTML (alternative Screen Reader)
  --html-watch [DIR]    Surveiller dossier et ouvrir automatiquement les HTML
  --html-setup          Configuration de l'export HTML automatique
  --update              Vérifier les mises à jour

Exemples:
  $0                       # Lancer PAC
  $0 document.pdf          # Ouvrir un PDF dans PAC
  $0 --debug               # Lancer avec messages Wine détaillés
  $0 --html-preview        # Ouvrir le dernier export HTML dans le navigateur
  $0 --html-watch          # Surveiller et ouvrir automatiquement les exports HTML
  $0 --reset               # Réinstaller PAC et Wine
  $0 --reset-wine          # Réinstaller Wine prefix (.NET)

Notes:
  • Certaines fonctionnalités Windows peuvent ne pas fonctionner parfaitement
  • Les messages "fixme:" de Wine sont normaux et généralement sans impact
  • Utilisez --debug si vous rencontrez des problèmes
  • Screen Reader Preview nécessite WebView2 (limitations sous Wine)

Site officiel PAC: https://pac.pdf-accessibility.org/
EOF
}

# Traitement des options
case "${1:-}" in
    -h|--help)
        show_help
        exit 0
        ;;
    -v|--version)
        echo "PAC 2024 Launcher v1.0.0"
        echo "PAC version: $PAC_VERSION"
        exit 0
        ;;
    --debug)
        DEBUG_MODE=1
        log_info "Mode debug activé - tous les messages Wine seront affichés"
        shift
        ;;
    --reset)
        log_warn "Réinitialisation complète de PAC..."
        rm -rf "$APP_SUPPORT"
        log_success "PAC réinitialisé. Relancez l'application."
        exit 0
        ;;
    --reset-wine)
        log_warn "Réinitialisation du Wine prefix..."
        if [ -d "$WINE_PREFIX" ]; then
            rm -rf "$WINE_PREFIX"
            log_success "Wine prefix supprimé"
        fi
        log_info "Relancez l'application pour reconfigurer Wine avec .NET Framework"
        exit 0
        ;;
    --install-webview2)
        log_info "Installation de Microsoft Edge WebView2..."
        check_homebrew
        check_wine
        install_webview2
        if [ $? -eq 0 ]; then
            log_success "WebView2 installé avec succès"
            log_info "Relancez PAC et essayez Screen Reader Preview"
        else
            log_error "Échec de l'installation de WebView2"
        fi
        exit $?
        ;;
    --diagnose-webview2)
        log_info "Diagnostic WebView2..."
        echo ""
        echo "═══════════════════════════════════════════"
        echo " Diagnostic WebView2 pour PAC"
        echo "═══════════════════════════════════════════"
        echo ""
        
        # Vérifier WebView2
        if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" ]; then
            WEBVIEW2_VERSION=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" | grep -E "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$" | head -n 1)
            if [ -n "$WEBVIEW2_VERSION" ]; then
                echo "✓ WebView2 installé: version $WEBVIEW2_VERSION"
            else
                echo "✗ WebView2 détecté mais version inconnue"
            fi
        else
            echo "✗ WebView2 NON installé"
        fi
        
        # Vérifier Visual C++ Redistributables
        if [ -f "$WINE_PREFIX/drive_c/windows/system32/msvcp140.dll" ]; then
            echo "✓ Visual C++ Redistributables (64-bit) installé"
        else
            echo "✗ Visual C++ Redistributables (64-bit) manquant"
        fi
        
        if [ -f "$WINE_PREFIX/drive_c/windows/syswow64/msvcp140.dll" ]; then
            echo "✓ Visual C++ Redistributables (32-bit) installé"
        else
            echo "✗ Visual C++ Redistributables (32-bit) manquant"
        fi
        
        # Vérifier les DLL overrides
        echo ""
        echo "Configuration DLL:"
        export WINEPREFIX="$WINE_PREFIX"
        "$WINE_BIN" reg query "HKCU\\Software\\Wine\\DllOverrides" 2>/dev/null | grep -E "(d3d11|dxgi|d3dcompiler)" || echo "  Aucune DLL override configurée"
        
        echo ""
        echo "═══════════════════════════════════════════"
        echo ""
        echo "Note: WebView2 a des limitations connues sous Wine."
        echo "Le Screen Reader Preview peut ne pas fonctionner"
        echo "correctement même avec tous les composants installés."
        echo ""
        echo "Pour réinstaller complètement:"
        echo "  $0 --reset-wine"
        echo "  $0 --install-webview2"
        echo ""
        exit 0
        ;;
    --html-preview|--html)
        # Trouver le script HTML preview helper
        SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
        HTML_HELPER="$SCRIPT_DIR/pac-html-preview.sh"
        
        if [ -f "$HTML_HELPER" ]; then
            "$HTML_HELPER" --open
        else
            log_error "Script HTML preview introuvable"
            log_info "Téléchargez-le depuis: https://github.com/VOTRE-REPO"
        fi
        exit $?
        ;;
    --html-watch)
        SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
        HTML_HELPER="$SCRIPT_DIR/pac-html-preview.sh"
        
        if [ -f "$HTML_HELPER" ]; then
            "$HTML_HELPER" --watch "${2:-}"
        else
            log_error "Script HTML preview introuvable"
        fi
        exit $?
        ;;
    --html-setup)
        SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
        HTML_HELPER="$SCRIPT_DIR/pac-html-preview.sh"
        
        if [ -f "$HTML_HELPER" ]; then
            "$HTML_HELPER" --setup
        else
            log_error "Script HTML preview introuvable"
        fi
        exit $?
        ;;
    --update)
        check_updates
        download_pac
        log_success "Mise à jour terminée"
        exit 0
        ;;
esac

# ═══════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════

main() {
    log_info "═══════════════════════════════════════════"
    log_info "  PAC 2026 pour macOS - Launcher v1.1.0"
    log_info "═══════════════════════════════════════════"
    echo
    
    # Vérifications
    check_homebrew
    
    # Installation si nécessaire
    check_updates
    install_wine
    download_pac
    setup_wine_prefix
    
    # Lancer PAC et capturer son PID
    echo
    PAC_PID=$(launch_pac "$@")
    
    echo
    log_success "PAC 2024 est en cours d'exécution"
    log_info "Ce Terminal se fermera automatiquement quand vous fermerez PAC"
    echo
    log_info "Appuyez sur Ctrl+C pour arrêter PAC immédiatement"
    
    # Attendre que le p4 pour macOS - Launcher v1.0
    # Vérifier toutes les 2 secondes si le processus est encore actif
    while kill -0 $PAC_PID 2>/dev/null; do
        sleep 2
    done
    
    echo
    log_success "PAC fermé - Fermeture automatique du Terminal dans 2 secondes..."
    sleep 2
}

main "$@"
