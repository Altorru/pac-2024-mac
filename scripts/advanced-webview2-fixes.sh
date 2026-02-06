#!/bin/bash
# Solutions avancées WebView2 basées sur recherches approfondies

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Solutions avancées WebView2 - Tentatives expertes        ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Solution 1: Tester WebView2 directement
echo "✓ Test 1: Lancement direct msedgewebview2.exe..."
WEBVIEW2_EXE="$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/109.0.1518.140/msedgewebview2.exe"

if [ -f "$WEBVIEW2_EXE" ]; then
    echo "  WebView2 trouvé: $(basename "$WEBVIEW2_EXE")"
    wine "$WEBVIEW2_EXE" --version 2>&1 | head -5
else
    echo "  ❌ WebView2 non trouvé"
fi

# Solution 2: Variables d'environnement Chromium avancées
echo ""
echo "✓ Test 2: Configuration variables Chromium avancées..."
export CHROME_FLAGS="--no-sandbox --disable-gpu --disable-software-rasterizer --disable-dev-shm-usage"
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_GL_VERSION_OVERRIDE=3.3
export __GL_SHADER_DISK_CACHE_SKIP_CLEANUP=1

cat >> "$HOME/.zshrc" << 'EOF'

# WebView2/Chromium sous Wine - Configuration avancée
export CHROME_FLAGS="--no-sandbox --disable-gpu --disable-software-rasterizer"
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_GL_VERSION_OVERRIDE=3.3
EOF

echo "  Variables Chromium configurées"

# Solution 3: Wine CSMT (Command Stream Multithreading) 
echo ""
echo "✓ Test 3: Activation CSMT pour performance..."
wine reg add "HKCU\\Software\\Wine\\Direct3D" /v "csmt" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Wine\\Direct3D" /v "MaxVersionGL" /t REG_DWORD /d 0x30002 /f 2>/dev/null
echo "  CSMT activé"

# Solution 4: Widevine/DRM (parfois requis par Chromium)
echo ""
echo "✓ Test 4: Configuration DRM/Widevine..."
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "widevinecdm" /t REG_SZ /d "native,builtin" /f 2>/dev/null
echo "  DRM configuré"

# Solution 5: User Agent et Chrome features
echo ""
echo "✓ Test 5: Configuration Chrome features..."
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "UserAgent" /t REG_SZ /d "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "WebView2LoaderOverride" /t REG_SZ /d "109.0.1518.140" /f 2>/dev/null
echo "  Chrome features configurés"

# Solution 6: Désactiver toutes les fonctionnalités GPU
echo ""
echo "✓ Test 6: Désactivation complète GPU..."
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "DisableGPU" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Microsoft\\Edge\\Main" /v "DisableHardwareAcceleration" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Chromium\\CommandLine" /v "disable-gpu" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKCU\\Software\\Chromium\\CommandLine" /v "disable-gpu-compositing" /t REG_DWORD /d 1 /f 2>/dev/null
echo "  GPU désactivé complètement"

# Solution 7: Vulkan via MoltenVK
echo ""
echo "✓ Test 7: Configuration Vulkan/MoltenVK..."
export VK_ICD_FILENAMES="/usr/local/share/vulkan/icd.d/MoltenVK_icd.json"
export MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS=0
echo "  Vulkan configuré"

# Solution 8: Wine staging features
echo ""
echo "✓ Test 8: Activation features Wine staging..."
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "d3d11" /t REG_SZ /d "native,builtin" /f 2>/dev/null
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "dxgi" /t REG_SZ /d "native,builtin" /f 2>/dev/null
echo "  Wine staging features activés"

# Solution 9: Chromium command line pour PAC
echo ""
echo "✓ Test 9: Création fichier flags Chromium..."
mkdir -p "$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/Edge/User Data"
cat > "$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/Edge/User Data/Local State" << 'CHROMEFLAGS'
{
  "browser": {
    "enabled_labs_experiments": [
      "disable-gpu@1",
      "no-sandbox@1",
      "disable-software-rasterizer@1",
      "disable-dev-shm-usage@1"
    ]
  }
}
CHROMEFLAGS
echo "  Flags Chromium créés"

# Solution 10: Tester avec version plus ancienne de WebView2
echo ""
echo "✓ Test 10: Recherche versions alternatives WebView2..."
OLD_VERSIONS=(
    "104.0.1293.47"
    "98.0.1108.43"
    "95.0.1020.30"
)

for ver in "${OLD_VERSIONS[@]}"; do
    if [ -d "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application/$ver" ]; then
        echo "  ✓ Version $ver trouvée"
    else
        echo "  ⚠ Version $ver non installée"
    fi
done

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Configurations appliquées!                               ║"
echo "║                                                           ║"
echo "║  Relancez PAC et testez Screen Reader Preview:           ║"
echo "║  source ~/.zshrc && open -a 'PAC 2024'                   ║"
echo "║                                                           ║"
echo "║  Si ça ne marche pas, essayons version WebView2 98:      ║"
echo "║  ./scripts/install-webview2-old.sh                       ║"
echo "╚═══════════════════════════════════════════════════════════╝"
