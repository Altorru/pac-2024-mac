#!/bin/bash

# Script pour afficher un avertissement sur Screen Reader Preview au premier lancement

WARNING_FILE="$HOME/Library/Application Support/PAC2024/.webview2-warning-shown"

# Vérifier si l'avertissement a déjà été affiché
if [ ! -f "$WARNING_FILE" ]; then
    osascript <<EOF
tell application "System Events"
    display dialog "⚠️ Limitation connue : Screen Reader Preview

La fonctionnalité Screen Reader Preview de PAC utilise Microsoft Edge WebView2 qui NE FONCTIONNE PAS sous Wine/macOS.

Lorsque vous essayez de l'utiliser, PAC crashera avec l'erreur :
\"The instance of CoreWebView2 is no longer valid because the browser process crashed.\"

✅ SOLUTIONS ALTERNATIVES :

1. Exporter le rapport HTML
   (File → Export Report → HTML)
   puis l'ouvrir dans Safari/Chrome

2. Utiliser les autres vues PAC :
   • Logical Structure
   • Tags
   • Reading Order
   • Reports

Toutes les autres fonctionnalités de PAC fonctionnent parfaitement sur macOS.

Documentation complète :
~/Downloads/PAC2024-macOS-Project/docs/WEBVIEW2-LIMITATIONS.md" buttons {"J'ai compris"} default button 1 with title "PAC 2024 pour macOS" with icon caution
end tell
EOF
    
    # Marquer l'avertissement comme affiché
    mkdir -p "$(dirname "$WARNING_FILE")"
    touch "$WARNING_FILE"
fi
