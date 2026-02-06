#!/bin/bash
# Diagnostic complet WebView2 + Wine

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Diagnostic WebView2 Approfondi                           ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# 1. Versions
echo "📦 Versions installées:"
echo "  Wine: $(wine --version)"
echo "  macOS: $(sw_vers -productVersion)"
echo "  Architecture: $(uname -m)"
echo ""

# 2. WebView2
echo "🌐 WebView2:"
if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" ]; then
    VERSIONS=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" | grep -E "^[0-9]")
    echo "  Versions installées:"
    echo "$VERSIONS" | while read ver; do
        echo "    - $ver"
        if [ -f "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/$ver/msedgewebview2.exe" ]; then
            echo "      ✓ msedgewebview2.exe présent"
        fi
    done
else
    echo "  ❌ WebView2 non installé"
fi
echo ""

# 3. Configuration Wine
echo "⚙️  Configuration Wine:"
echo "  Prefix: $WINE_PREFIX"
echo "  Architecture: $(wine reg query "HKLM\\System\\CurrentControlSet\\Control\\Session Manager\\Environment" /v PROCESSOR_ARCHITECTURE 2>&1 | grep REG_SZ | awk '{print $NF}')"
echo "  Windows version: $(wine reg query "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentVersion 2>&1 | grep REG_SZ | awk '{print $NF}')"
echo ""

# 4. DLL Overrides critiques
echo "🔧 DLL Overrides:"
CRITICAL_DLLS=("msedgewebview2.exe" "EmbeddedBrowserWebView.dll" "d3d11" "dxgi" "ucrtbase")
for dll in "${CRITICAL_DLLS[@]}"; do
    OVERRIDE=$(wine reg query "HKCU\\Software\\Wine\\DllOverrides" /v "$dll" 2>&1 | grep REG_SZ | awk '{print $NF}')
    if [ -n "$OVERRIDE" ]; then
        echo "  ✓ $dll: $OVERRIDE"
    else
        echo "  ⚠ $dll: non configuré"
    fi
done
echo ""

# 5. Variables d'environnement
echo "🌍 Variables Chromium:"
[ -n "$CHROME_SANDBOX" ] && echo "  ✓ CHROME_SANDBOX=$CHROME_SANDBOX" || echo "  ⚠ CHROME_SANDBOX non défini"
[ -n "$CHROME_FLAGS" ] && echo "  ✓ CHROME_FLAGS=$CHROME_FLAGS" || echo "  ⚠ CHROME_FLAGS non défini"
[ -n "$LIBGL_ALWAYS_SOFTWARE" ] && echo "  ✓ LIBGL_ALWAYS_SOFTWARE=$LIBGL_ALWAYS_SOFTWARE" || echo "  ⚠ LIBGL_ALWAYS_SOFTWARE non défini"
echo ""

# 6. Processus en cours
echo "🔍 Processus Wine actifs:"
ps aux | grep -E "wine|msedge|PAC" | grep -v grep | awk '{print "  " $11 " (PID: " $2 ")"}'
echo ""

# 7. Logs récents
echo "📝 Erreurs récentes (5 dernières):"
if [ -f "/tmp/webview2-install.log" ]; then
    grep -i "error\|fail\|crash" /tmp/webview2-install.log | tail -5 | sed 's/^/  /'
else
    echo "  Aucun log trouvé"
fi
echo ""

# 8. Test lancement WebView2
echo "🧪 Test lancement WebView2:"
WEBVIEW2_EXE="$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/109.0.1518.140/msedgewebview2.exe"
if [ -f "$WEBVIEW2_EXE" ]; then
    echo "  Tentative de lancement..."
    timeout 3 wine "$WEBVIEW2_EXE" --version 2>&1 | head -3 | sed 's/^/  /'
    echo "  (timeout après 3s)"
else
    echo "  ❌ Exécutable non trouvé"
fi
echo ""

# 9. Compatibilité GPU
echo "🎮 Support GPU/Graphique:"
if command -v vulkaninfo &> /dev/null; then
    echo "  ✓ Vulkan disponible"
    vulkaninfo --summary 2>&1 | grep -E "deviceName|driverVersion" | head -2 | sed 's/^/  /'
else
    echo "  ⚠ Vulkan non disponible"
fi

if [ -f "/usr/local/share/vulkan/icd.d/MoltenVK_icd.json" ]; then
    echo "  ✓ MoltenVK installé"
else
    echo "  ⚠ MoltenVK non trouvé"
fi
echo ""

# 10. Recommandations
echo "💡 Recommandations:"
if ! grep -q "CHROME_SANDBOX=0" ~/.zshrc; then
    echo "  ⚠ Ajoutez export CHROME_SANDBOX=0 dans ~/.zshrc"
fi

if [ ! -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/98"* ]; then
    echo "  💡 Essayez WebView2 version 98 (plus compatible)"
    echo "     ./scripts/install-webview2-old.sh"
fi

WEBVIEW_COUNT=$(ls "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application" 2>/dev/null | grep -E "^[0-9]" | wc -l)
if [ "$WEBVIEW_COUNT" -gt 1 ]; then
    echo "  ⚠ Plusieurs versions WebView2 détectées - nettoyer?"
fi

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Diagnostic terminé!                                      ║"
echo "╚═══════════════════════════════════════════════════════════╝"
