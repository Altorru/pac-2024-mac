#!/bin/bash
# Script de création du DMG pour PAC 2024 macOS

set -e

# Variables
APP_NAME="PAC 2024"
VERSION="1.0.0"
DMG_NAME="PAC-2024-v${VERSION}"
DIST_DIR="$(pwd)/dist"
DMG_DIR="$(pwd)/dmg-temp"
BACKGROUND_IMG="$(pwd)/resources/dmg-background.png"

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

echo_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

echo
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║         Création du DMG pour PAC 2026 macOS               ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo

# Vérifier que l'app existe
if [ ! -d "$DIST_DIR/${APP_NAME}.app" ]; then
    echo "Erreur: L'application n'existe pas. Lancez d'abord ./scripts/build.sh"
    exit 1
fi

# Vérifier create-dmg
if ! command -v create-dmg &> /dev/null; then
    echo_info "Installation de create-dmg..."
    brew install create-dmg
fi

# Créer le dossier temporaire
echo_info "Préparation du DMG..."
rm -rf "$DMG_DIR"
mkdir -p "$DMG_DIR"

# Copier l'app
cp -R "$DIST_DIR/${APP_NAME}.app" "$DMG_DIR/"

# Créer un lien vers Applications
ln -s /Applications "$DMG_DIR/Applications"

# Copier le README si disponible
if [ -f "README.md" ]; then
    cp "README.md" "$DMG_DIR/LISEZMOI.txt"
fi

# Créer le DMG
echo_info "Création du DMG..."

if [ -f "$BACKGROUND_IMG" ]; then
    # Avec image de fond personnalisée
    create-dmg \
        --volname "${APP_NAME}" \
        --volicon "resources/icon.icns" \
        --background "$BACKGROUND_IMG" \
        --window-pos 200 120 \
        --window-size 800 400 \
        --icon-size 100 \
        --icon "${APP_NAME}.app" 200 190 \
        --hide-extension "${APP_NAME}.app" \
        --app-drop-link 600 185 \
        "$DIST_DIR/${DMG_NAME}.dmg" \
        "$DMG_DIR"
else
    # Sans image de fond
    create-dmg \
        --volname "${APP_NAME}" \
        --window-pos 200 120 \
        --window-size 600 300 \
        --icon-size 100 \
        --icon "${APP_NAME}.app" 175 120 \
        --hide-extension "${APP_NAME}.app" \
        --app-drop-link 425 120 \
        "$DIST_DIR/${DMG_NAME}.dmg" \
        "$DMG_DIR"
fi

# Nettoyage
rm -rf "$DMG_DIR"

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo_success "DMG créé avec succès !"
echo
echo "  📀 Fichier: $DIST_DIR/${DMG_NAME}.dmg"
echo "  📊 Taille: $(du -h "$DIST_DIR/${DMG_NAME}.dmg" | cut -f1)"
echo
echo "Pour tester le DMG:"
echo "  open \"$DIST_DIR/${DMG_NAME}.dmg\""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
