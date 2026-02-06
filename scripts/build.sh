#!/bin/bash
# Script de build pour PAC 2024 macOS

set -e

# Variables
APP_NAME="PAC 2024"
VERSION="1.0.0"
BUNDLE_ID="com.community.pac2024"
BUILD_DIR="$(pwd)/build"
DIST_DIR="$(pwd)/dist"
RESOURCES_DIR="$(pwd)/resources"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

echo_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

echo_error() {
    echo -e "${RED}[✗]${NC} $1"
}

echo_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Banner
cat << "EOF"
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║         PAC 2024 pour macOS - Build System                ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
EOF

echo
echo_info "Version: $VERSION"
echo_info "Bundle ID: $BUNDLE_ID"
echo

# Nettoyage
echo_info "Nettoyage des builds précédents..."
rm -rf "$BUILD_DIR" "$DIST_DIR"
mkdir -p "$BUILD_DIR" "$DIST_DIR"
echo_success "Nettoyé"

# Créer la structure de l'app
echo_info "Création de la structure de l'application..."
APP_DIR="$BUILD_DIR/${APP_NAME}.app"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"
echo_success "Structure créée"

# Copier Info.plist
echo_info "Configuration de l'application..."
if [ -f "$RESOURCES_DIR/Info.plist" ]; then
    cp "$RESOURCES_DIR/Info.plist" "$APP_DIR/Contents/"
else
    echo_error "Info.plist introuvable dans $RESOURCES_DIR"
    exit 1
fi
echo_success "Info.plist configuré"

# Copier l'icône si elle existe
if [ -f "$RESOURCES_DIR/icon.icns" ]; then
    echo_info "Ajout de l'icône..."
    cp "$RESOURCES_DIR/icon.icns" "$APP_DIR/Contents/Resources/"
    echo_success "Icône ajoutée"
else
    echo_warn "Icône non trouvée - génération d'une icône par défaut..."
    # Créer une icône simple si nécessaire
    # (Nécessite ImageMagick ou sips)
fi

# Copier le launcher
echo_info "Intégration du launcher..."
if [ -f "$RESOURCES_DIR/launcher.sh" ]; then
    cp "$RESOURCES_DIR/launcher.sh" "$APP_DIR/Contents/Resources/launcher.sh"
    chmod +x "$APP_DIR/Contents/Resources/launcher.sh"
else
    echo_error "launcher.sh introuvable dans $RESOURCES_DIR"
    exit 1
fi

# Copier le script HTML preview helper
if [ -f "$SCRIPT_DIR/pac-html-preview.sh" ]; then
    cp "$SCRIPT_DIR/pac-html-preview.sh" "$APP_DIR/Contents/Resources/pac-html-preview.sh"
    chmod +x "$APP_DIR/Contents/Resources/pac-html-preview.sh"
fi

echo_success "Launcher intégré"

# Créer un wrapper bash qui lance Terminal.app avec le script
cat > "$APP_DIR/Contents/MacOS/PAC2024Launcher" << 'LAUNCHER_EOF'
#!/bin/bash
# Wrapper principal pour PAC 2024

# Obtenir le chemin du bundle
BUNDLE_PATH="$(cd "$(dirname "$0")/../.." && pwd)"
LAUNCHER_SCRIPT="$BUNDLE_PATH/Contents/Resources/launcher.sh"

# Vérifier que le script existe
if [ ! -f "$LAUNCHER_SCRIPT" ]; then
    osascript -e 'display alert "Erreur" message "Le launcher PAC est introuvable."'
    exit 1
fi

# Lancer dans Terminal.app et fermer automatiquement à la fin
osascript <<EOF_OSASCRIPT
tell application "Terminal"
    activate
    set newWindow to do script "cd \"$BUNDLE_PATH/Contents/Resources\" && bash \"$LAUNCHER_SCRIPT\" \"$@\"; exit"
    
    -- Attendre que la fenêtre se ferme (le script se termine)
    repeat
        delay 1
        if not (exists newWindow) then
            exit repeat
        end if
        try
            if not busy of newWindow then
                -- Le script est terminé, fermer la fenêtre
                close newWindow
                exit repeat
            end if
        end try
    end repeat
end tell
EOF_OSASCRIPT
LAUNCHER_EOF

chmod +x "$APP_DIR/Contents/MacOS/PAC2024Launcher"

# Copier le vrai script launcher dans Resources
if [ -f "$RESOURCES_DIR/launcher.sh" ]; then
    cp "$RESOURCES_DIR/launcher.sh" "$APP_DIR/Contents/Resources/launcher.sh"
    chmod +x "$APP_DIR/Contents/Resources/launcher.sh"
fi

# Copier le README
if [ -f "README.md" ]; then
    cp "README.md" "$APP_DIR/Contents/Resources/"
fi

# Signer l'application (optionnel - nécessite un certificat développeur)
if command -v codesign &> /dev/null; then
    echo_info "Signature de l'application..."
    codesign --force --deep --sign - "$APP_DIR" 2>/dev/null || echo_warn "Signature échouée (normal sans certificat)"
fi

# Copier l'app dans dist
echo_info "Finalisation..."
cp -R "$APP_DIR" "$DIST_DIR/"
echo_success "Application construite avec succès !"

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo_success "Build terminé !"
echo
echo "  📦 Application: $DIST_DIR/${APP_NAME}.app"
echo "  📝 Version: $VERSION"
echo
echo "Pour tester l'application:"
echo "  open \"$DIST_DIR/${APP_NAME}.app\""
echo
echo "Pour créer un DMG:"
echo "  ./scripts/create-dmg.sh"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
