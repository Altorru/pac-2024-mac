#!/bin/bash
# Installation WebView2 version plus ancienne (mieux supportée par Wine)

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Installation WebView2 version ancienne (98.0)            ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Version 98 est connue pour mieux fonctionner sous Wine
WEBVIEW2_OLD_URL="https://msedge.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/d5031bdf-37a7-4013-b712-6b2b71764d8f/MicrosoftEdgeWebView2RuntimeInstallerX64.exe"
WEBVIEW2_98="$HOME/Downloads/WebView2_98.exe"

echo "ℹ️  Téléchargement WebView2 98.0.1108.62 (version stable Wine)..."
curl -L -o "$WEBVIEW2_98" "https://msedge.sf.dl.delivery.mp.microsoft.com/filestreamingservice/files/7cd7db6b-5fb1-472a-93bd-db1e210ce8a8/MicrosoftEdgeWebView2RuntimeInstallerX64.exe" 2>&1 | grep -E "%" | tail -1

if [ -f "$WEBVIEW2_98" ]; then
    echo "✅ WebView2 98 téléchargé"
    
    echo "ℹ️  Installation WebView2 98..."
    wine "$WEBVIEW2_98" /silent /install 2>&1 | tee /tmp/webview98-install.log | grep -E "Error|Success|Install" || true
    
    echo ""
    echo "✅ Installation terminée!"
    echo ""
    echo "Vérification..."
    
    if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/98"* ]; then
        echo "✅ WebView2 98 installé avec succès!"
    else
        echo "⚠️  Vérifiez: $WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/"
    fi
else
    echo "❌ Échec du téléchargement"
fi

echo ""
echo "Relancez PAC: source ~/.zshrc && open -a 'PAC 2024'"
