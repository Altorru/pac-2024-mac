#!/bin/bash
# Script de diagnostic pour PAC 2024 macOS

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║       PAC 2024 pour macOS - Diagnostic                    ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo

# Informations système
echo "📊 Informations système"
echo "  • macOS version    : $(sw_vers -productVersion)"
echo "  • Build            : $(sw_vers -buildVersion)"
echo "  • Architecture     : $(uname -m)"
echo

# Vérifier Homebrew
echo "🍺 Homebrew"
if command -v brew &> /dev/null; then
    echo "  ✅ Installé       : $(which brew)"
    echo "  • Version         : $(brew --version | head -n 1)"
    echo "  • Prefix          : $(brew --prefix)"
else
    echo "  ❌ NON INSTALLÉ"
    
    # Chercher dans les emplacements standards
    if [ -f "/opt/homebrew/bin/brew" ]; then
        echo "  ⚠️  Trouvé dans   : /opt/homebrew/bin/brew (non dans PATH)"
    elif [ -f "/usr/local/bin/brew" ]; then
        echo "  ⚠️  Trouvé dans   : /usr/local/bin/brew (non dans PATH)"
    fi
fi
echo

# Vérifier Wine
echo "🍷 Wine"
wine_found=false

# Emplacements possibles
wine_locations=(
    "$(brew --prefix 2>/dev/null)/bin/wine"
    "/Applications/Wine Stable.app/Contents/Resources/wine/bin/wine"
    "/opt/homebrew/bin/wine"
    "/usr/local/bin/wine"
    "$HOME/Library/Application Support/PAC2024/wine/bin/wine"
)

for wine_path in "${wine_locations[@]}"; do
    if [ -f "$wine_path" ]; then
        echo "  ✅ Trouvé         : $wine_path"
        wine_found=true
        
        # Vérifier si exécutable
        if [ -x "$wine_path" ]; then
            version=$("$wine_path" --version 2>/dev/null || echo "erreur")
            echo "     Version      : $version"
        else
            echo "     ⚠️  Non exécutable"
        fi
        
        # Vérifier la quarantaine macOS
        if xattr -l "$wine_path" 2>/dev/null | grep -q "com.apple.quarantine"; then
            echo "     ⚠️  Bloqué par Gatekeeper (quarantaine active)"
        fi
    fi
done

# Vérifier Wine Stable.app
if [ -d "/Applications/Wine Stable.app" ]; then
    echo "  ✅ Wine Stable.app installé"
    if xattr -l "/Applications/Wine Stable.app" 2>/dev/null | grep -q "com.apple.quarantine"; then
        echo "     ⚠️  Bloqué par Gatekeeper - Exécutez:"
        echo "         xattr -rd com.apple.quarantine '/Applications/Wine Stable.app'"
    fi
fi

if ! $wine_found; then
    echo "  ❌ NON INSTALLÉ"
fi
echo

# Vérifier PAC
echo "📄 PAC 2024"
PAC_DIR="$HOME/Library/Application Support/PAC2024"
if [ -d "$PAC_DIR" ]; then
    echo "  ✅ Dossier existe : $PAC_DIR"
    
    if [ -f "$PAC_DIR/PAC/PAC.exe" ]; then
        echo "  ✅ PAC.exe trouvé"
        echo "     Taille       : $(du -h "$PAC_DIR/PAC/PAC.exe" | cut -f1)"
    else
        echo "  ❌ PAC.exe non trouvé"
        
        # Chercher PAC.exe
        pac_exe=$(find "$PAC_DIR" -name "PAC.exe" -type f 2>/dev/null | head -n 1)
        if [ -n "$pac_exe" ]; then
            echo "  ⚠️  Trouvé dans   : $pac_exe"
        fi
    fi
    
    if [ -d "$PAC_DIR/wine-prefix" ]; then
        echo "  ✅ Wine prefix configuré"
    else
        echo "  ⚠️  Wine prefix non configuré"
    fi
else
    echo "  ❌ Pas encore installé"
fi
echo

# Vérifier PATH
echo "🔍 PATH actuel"
echo "$PATH" | tr ':' '\n' | while read -r p; do
    echo "  • $p"
done
echo

# Permissions
echo "🔐 Permissions"
APP_PATH="/Applications/PAC 2024.app"
if [ -d "$APP_PATH" ]; then
    echo "  • Application     : $APP_PATH"
    echo "  • Propriétaire    : $(ls -ld "$APP_PATH" | awk '{print $3":"$4}')"
    echo "  • Permissions     : $(ls -ld "$APP_PATH" | awk '{print $1}')"
    
    if [ -x "$APP_PATH/Contents/MacOS/PAC2024Launcher" ]; then
        echo "  ✅ Launcher exécutable"
    else
        echo "  ❌ Launcher non exécutable"
    fi
else
    echo "  ⚠️  Application non installée dans /Applications"
fi
echo

# Vérifier la connectivité
echo "🌐 Connectivité"
if ping -c 1 pac.pdf-accessibility.org &> /dev/null; then
    echo "  ✅ Accès à pac.pdf-accessibility.org"
else
    echo "  ❌ Impossible d'accéder à pac.pdf-accessibility.org"
fi
echo

# Suggestions
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "💡 Solutions aux problèmes courants"
echo

if [ -d "/Applications/Wine Stable.app" ]; then
    if xattr -l "/Applications/Wine Stable.app" 2>/dev/null | grep -q "com.apple.quarantine"; then
        echo "🔓 Pour débloquer Wine (bloqué par Gatekeeper) :"
        echo "   xattr -rd com.apple.quarantine '/Applications/Wine Stable.app'"
        echo
    fi
fi

if ! command -v brew &> /dev/null; then
    echo "🍺 Pour installer Homebrew :"
    echo "   /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
    echo
fi

if ! $wine_found; then
    echo "🍷 Pour installer Wine :"
    echo "   brew install --cask wine-stable"
    echo
fi

echo "📋 Pour réinitialiser PAC complètement :"
echo "   rm -rf ~/Library/Application\\ Support/PAC2024"
echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "💡 Suggestions"
if ! command -v brew &> /dev/null; then
    echo "  • Installer Homebrew : /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
fi

if ! $wine_found; then
    echo "  • Installer Wine : brew install --cask wine-stable"
fi

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Diagnostic terminé"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
