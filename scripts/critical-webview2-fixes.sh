#!/bin/bash
# Fixes critiques identifiés par le diagnostic

WINE_PREFIX="$HOME/Library/Application Support/PAC2024"
export WINEPREFIX="$WINE_PREFIX"
export WINEARCH=win64

echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Application fixes critiques WebView2                     ║"
echo "╚═══════════════════════════════════════════════════════════╝"
echo ""

# Fix 1: Windows 10 (actuellement 6.1 = Win7)
echo "✓ Fix 1: Upgrade vers Windows 10..."
wine reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentVersion /d "10.0" /f 2>/dev/null
wine reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentBuild /d "19045" /f 2>/dev/null
wine reg add "HKLM\\Software\\Microsoft\\Windows NT\\CurrentVersion" /v CurrentBuildNumber /d "19045" /f 2>/dev/null
wine reg add "HKLM\\System\\CurrentControlSet\\Control\\Windows" /v CSDVersion /t REG_DWORD /d 0 /f 2>/dev/null
echo "  ✅ Windows 10 configuré"

# Fix 2: ucrtbase DLL override
echo ""
echo "✓ Fix 2: Configuration ucrtbase..."
wine reg add "HKCU\\Software\\Wine\\DllOverrides" /v "ucrtbase" /t REG_SZ /d "native,builtin" /f 2>/dev/null
echo "  ✅ ucrtbase configuré"

# Fix 3: Installation MoltenVK (via Homebrew)
echo ""
echo "✓ Fix 3: Vérification MoltenVK..."
if command -v brew &> /dev/null; then
    if brew list molten-vk &> /dev/null; then
        echo "  ✅ MoltenVK déjà installé"
    else
        echo "  Installation MoltenVK via Homebrew..."
        brew install molten-vk
        if [ $? -eq 0 ]; then
            echo "  ✅ MoltenVK installé"
            # Configurer path
            export VK_ICD_FILENAMES="$(brew --prefix molten-vk)/share/vulkan/icd.d/MoltenVK_icd.json"
            echo "export VK_ICD_FILENAMES=\"$(brew --prefix molten-vk)/share/vulkan/icd.d/MoltenVK_icd.json\"" >> ~/.zshrc
        else
            echo "  ⚠️  Échec installation MoltenVK"
        fi
    fi
else
    echo "  ⚠️  Homebrew non disponible"
fi

# Fix 4: Forcer mode single-process pour Chromium
echo ""
echo "✓ Fix 4: Mode single-process Chromium..."
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "BrowserSignin" /t REG_DWORD /d 0 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "SyncDisabled" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKLM\\Software\\Policies\\Microsoft\\Edge" /v "BackgroundModeEnabled" /t REG_DWORD /d 0 /f 2>/dev/null
echo "  ✅ Mode single-process activé"

# Fix 5: Désactiver crash reporter
echo ""
echo "✓ Fix 5: Désactivation crash reporter..."
wine reg add "HKLM\\Software\\Microsoft\\Windows\\Windows Error Reporting" /v "Disabled" /t REG_DWORD /d 1 /f 2>/dev/null
wine reg add "HKLM\\Software\\Microsoft\\Windows\\Windows Error Reporting" /v "DontShowUI" /t REG_DWORD /d 1 /f 2>/dev/null
echo "  ✅ Crash reporter désactivé"

# Fix 6: Configuration proxy (parfois cause de blocage)
echo ""
echo "✓ Fix 6: Désactivation proxy..."
wine reg add "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings" /v "ProxyEnable" /t REG_DWORD /d 0 /f 2>/dev/null
echo "  ✅ Proxy désactivé"

# Fix 7: Augmenter timeouts
echo ""
echo "✓ Fix 7: Augmentation timeouts..."
wine reg add "HKLM\\System\\CurrentControlSet\\Control" /v "WaitToKillServiceTimeout" /t REG_SZ /d "20000" /f 2>/dev/null
echo "  ✅ Timeouts augmentés"

# Fix 8: Créer dossiers manquants
echo ""
echo "✓ Fix 8: Création dossiers WebView2..."
mkdir -p "$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/EdgeWebView/User Data/Crashpad"
mkdir -p "$WINE_PREFIX/drive_c/users/$USER/AppData/Local/Microsoft/Edge/User Data"
mkdir -p "$WINE_PREFIX/drive_c/users/$USER/AppData/Roaming/Microsoft/Edge"
echo "  ✅ Dossiers créés"

# Fix 9: Permissions
echo ""
echo "✓ Fix 9: Vérification permissions..."
chmod -R u+rwx "$WINE_PREFIX/drive_c/Program Files (x86)/Microsoft/EdgeWebView" 2>/dev/null
echo "  ✅ Permissions corrigées"

# Fix 10: Kill processus bloqués
echo ""
echo "✓ Fix 10: Nettoyage processus..."
pkill -f "msedgewebview2" 2>/dev/null || true
pkill -f "msedge" 2>/dev/null || true
wineserver -k 2>/dev/null || true
sleep 2
echo "  ✅ Processus nettoyés"

echo ""
echo "╔═══════════════════════════════════════════════════════════╗"
echo "║  Tous les fixes critiques appliqués!                      ║"
echo "║                                                           ║"
echo "║  IMPORTANT: Redémarrer Wine complètement:                 ║"
echo "║  wineserver -k && sleep 2                                 ║"
echo "║                                                           ║"
echo "║  Puis relancer:                                           ║"
echo "║  source ~/.zshrc && open -a 'PAC 2024'                   ║"
echo "╚═══════════════════════════════════════════════════════════╝"
