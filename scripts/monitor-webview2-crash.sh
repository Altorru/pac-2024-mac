#!/bin/bash
# Moniteur de crash Chromium en temps réel

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
LOG_DIR="$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/EdgeWebView/EBWebView/Crashpad/reports"

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Moniteur de crash WebView2/Chromium                      ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""
echo "Surveillance des logs en temps réel..."
echo "Appuyez sur Ctrl+C pour arrêter"
echo ""

# Créer le dossier si nécessaire
mkdir -p "$LOG_DIR"

# Surveiller les processus msedgewebview2
echo "Processus WebView2 actifs:"
ps aux | grep msedgewebview2 | grep -v grep || echo "  Aucun processus WebView2 détecté"
echo ""

# Surveiller les logs Wine
echo "Logs Wine récents (Chromium):"
if [ -f "/tmp/wine.err" ]; then
    tail -20 "/tmp/wine.err" | grep -i "chrome\|edge\|webview\|crash" || echo "  Aucune erreur détectée"
else
    echo "  Fichier /tmp/wine.err introuvable"
fi
echo ""

# Vérifier la mémoire partagée (peut causer crash)
echo "Vérification mémoire partagée (dev-shm):"
df -h /dev/shm 2>/dev/null || echo "  /dev/shm non disponible (normal sur macOS)"
echo ""

# Surveiller les fichiers de crash
echo "Crashpad reports:"
if [ -d "$LOG_DIR" ]; then
    ls -lth "$LOG_DIR" 2>/dev/null | head -5 || echo "  Aucun rapport de crash"
else
    echo "  Dossier Crashpad introuvable"
fi
echo ""

# Variables d'environnement Chromium
echo "Variables d'environnement Chromium actuelles:"
env | grep -i "CHROME\|CHROMIUM\|EDGE" || echo "  Aucune variable spécifique"
echo ""

# Test rendu logiciel
echo "Configuration GPU/rendu:"
WINEPREFIX="$WINE_PREFIX" wine reg query "HKCU\\Software\\Microsoft\\Edge\\Main" 2>/dev/null | grep -i "gpu\|render" || echo "  Aucune config détectée"
echo ""

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Diagnostic complet effectué                              ║"
echo "║                                                           ║"
echo "║  Si Screen Reader Preview crash toujours:                 ║"
echo "║  1. Vérifiez les processus ci-dessus                      ║"
echo "║  2. Cherchez des erreurs dans les logs                    ║"
echo "║  3. Essayez WINEDEBUG=+all pour logs détaillés           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
