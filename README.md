# 🍎 PAC 2024 for macOS

<div align="center">

![PAC 2024 Logo](resources/screenshot.png)

**Lanceur macOS non-officiel pour PAC (PDF Accessibility Checker) 2024**

[![GitHub release](https://img.shields.io/github/v/release/VOTRE-USERNAME/PAC2024-macOS)](https://github.com/Altorru/pac-2024-mac/releases)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-10.15+-green.svg)](https://www.apple.com/macos/)

[Télécharger](https://github.com/Altorru/pac-2024-mac/releases/latest) • [Signaler un bug](https://github.com/Altorru/pac-2024-mac/issues) • [Documentation](https://pac.pdf-accessibility.org/)

</div>

---

## 📖 À propos

PAC (PDF Accessibility Checker) est l'outil **gratuit** de référence mondiale pour vérifier l'accessibilité des documents PDF selon les normes PDF/UA et WCAG 2.1.

**Ce projet** fournit un wrapper macOS qui permet d'exécuter PAC 2024 (logiciel Windows uniquement) nativement sur macOS grâce à Wine, avec une installation automatique et une interface native.

> ⚠️ **Note importante** : Ce projet est un **lanceur non-officiel**. PAC 2024 est développé par [axes4 GmbH](https://www.axes4.com/) et est téléchargé depuis leur site officiel lors de la première utilisation.

## ✨ Fonctionnalités

- ✅ **Installation automatique** - Wine et PAC sont configurés au premier lancement
- 🎨 **Application native macOS** - Icône dans le Dock, intégration complète
- 🔄 **Mises à jour automatiques** - Notification des nouvelles versions de PAC
- 🍎 **Support Apple Silicon** - Fonctionne sur M1/M2/M3
- 🌍 **Multilingue** - Interface en anglais et allemand

## 🚀 Installation

### Méthode 1 : Téléchargement direct (Recommandé)

1. Téléchargez le dernier fichier `.dmg` depuis [Releases](https://github.com/Altorru/pac-2024-mac/releases/latest)
2. Ouvrez le fichier `.dmg`
3. Glissez **PAC 2024.app** dans votre dossier Applications
4. Lancez l'application (clic droit > Ouvrir si macOS bloque)

### Méthode 2 : Homebrew (Bientôt disponible)

```bash
brew install --cask pac-2024
```

## 📋 Configuration requise

- **macOS** : 10.15 (Catalina) ou plus récent
- **Processeur** : Intel ou Apple Silicon (M1/M2/M3)
- **Espace disque** : ~500 MB
- **RAM** : 4 GB minimum (8 GB recommandé)

## 🎯 Utilisation

1. **Premier lancement** :
   - Un Terminal s'ouvre automatiquement
   - Wine et PAC se configurent (~5-10 minutes)
   - Un indicateur de progression s'affiche

2. **Vérifier un PDF** :
   - Glissez-déposez un fichier PDF sur l'icône de l'app
   - Ou ouvrez l'app et utilisez le bouton "Ouvrir"

3. **Fermeture** :
   - Fermez PAC normalement
   - Le Terminal se fermera automatiquement après 2 secondes

4. **Résultats** :
   - PAC affiche les problèmes d'accessibilité détectés
   - Exportez un rapport PDF/UA conforme

## 🏗 Compilation depuis les sources

### Prérequis

```bash
# Installer Homebrew si nécessaire
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Installer les dépendances
brew install create-dmg
```

### Build

```bash
# Cloner le repository
git clone https://github.com/Altorru/pac-2024-mac.git
cd PAC2024-macOS

# Rendre les scripts exécutables
chmod +x scripts/*.sh

# Compiler l'application
./scripts/build.sh

# Créer le DMG
./scripts/create-dmg.sh
```

L'application sera dans `dist/PAC 2024.app` et le DMG dans `dist/PAC-2024-v1.0.0.dmg`.

## 🔧 Dépannage

### L'application ne s'ouvre pas

```bash
# Autoriser l'app dans les préférences système
sudo xattr -rd com.apple.quarantine "/Applications/PAC 2024.app"
```

### Wine ne démarre pas

```bash
# Réinstaller Wine via l'app
rm -rf ~/Library/Application\ Support/PAC2024
# Relancez l'app
```

### Problème de performance

- Sur Apple Silicon : Assurez-vous que Rosetta 2 est installé
  ```bash
  softwareupdate --install-rosetta
  ```

### Certaines fenêtres ne fonctionnent pas correctement

**C'est normal** - PAC est une application Windows et certaines fonctionnalités peuvent ne pas fonctionner parfaitement via Wine :

- ❌ **Screen Reader Preview** (WebView2/Chromium - limitation technique majeure)
  - 💡 **Solution** : Utilisez **HTML Preview Helper** - Alternative automatique gratuite
- ⚠️ Clavier virtuel Windows
- ⚠️ Certains dialogues système
- ⚠️ Fonctionnalités spécifiques à Windows 10/11

**✅ Ce qui fonctionne parfaitement** :
- Vérification d'accessibilité PDF (checks complets)
- Corrections manuelles (tags, reading order, structure)
- Génération et export de rapports (PDF, HTML, XML)
- **Export HTML + Preview automatique** (alternative à Screen Reader Preview)
- Logical Structure editing
- Metadata editing
- Alternative text management
- Language settings

### HTML Preview Helper (Alternative à Screen Reader Preview)

**Workflow simple** :
1. Dans PAC : File → Export Report → HTML Format
2. Terminal : `pac-html` (ouvre automatiquement dans Safari/Chrome)

**Mode automatique** :
```bash
# Surveillez un dossier et ouvrez automatiquement les nouveaux exports
pac-watch ~/Documents/PAC
```

**Configuration** :
```bash
# Guide de configuration initial
pac-setup
```

**Raccourcis recommandés** (ajoutez à `~/.zshrc` ou `~/.bashrc`) :
```bash
alias pac='open -a "PAC 2024"'
alias pac-html='/Applications/PAC\ 2024.app/Contents/Resources/pac-html-preview.sh --open'
alias pac-watch='/Applications/PAC\ 2024.app/Contents/Resources/pac-html-preview.sh --watch'
alias pac-setup='/Applications/PAC\ 2024.app/Contents/Resources/pac-html-preview.sh --setup'
```

**Solutions** :
- La plupart des fonctionnalités principales de PAC fonctionnent correctement
- Les messages "fixme:" dans le Terminal sont normaux et sans danger
- Pour voir les logs détaillés : lancez avec `--debug`

```bash
# Lancer en mode debug
/Applications/PAC\ 2024.app/Contents/Resources/launcher.sh --debug
```

### ⚠️ Screen Reader Preview ne fonctionne pas (Limitation connue)

Le **Screen Reader Preview** utilise Microsoft Edge WebView2 (basé sur Chromium) qui **ne fonctionne PAS sous Wine/macOS** en raison de limitations techniques fondamentales.

**Erreur typique** :
```
The instance of CoreWebView2 is no longer valid because the browser process crashed.
```

**Pourquoi ?**
- Wine ne peut pas exécuter les applications Chromium modernes
- WebView2 nécessite un support GPU/DirectX complet et des API Windows 10/11
- Le processus de rendu crash systématiquement même avec tous les composants installés

**✅ Solutions alternatives (RECOMMANDÉES)** :

1. **Exporter le rapport HTML** :
   - Menu PAC : File → Export Report → HTML Format
   - Ouvrir le fichier dans Safari/Chrome sur macOS
   - Contient les mêmes informations accessibles

2. **Utiliser les autres vues PAC** :
   - Logical Structure (arbre de structure)
   - Tags (vue des balises)
   - Reading Order (ordre de lecture)
   - Reports (rapports textuels)

3. **Windows natif** (pour Screen Reader Preview uniquement) :
   - Machine virtuelle Windows (Parallels, VMware, VirtualBox)
   - Boot Camp (Mac Intel uniquement)
   - PC Windows séparé

**Diagnostic** :
```bash
# Vérifier l'état de WebView2
/Applications/PAC\ 2024.app/Contents/Resources/launcher.sh --diagnose-webview2
```

**Important** : Toutes les autres fonctionnalités de PAC fonctionnent parfaitement sur macOS. Seul Screen Reader Preview est affecté par cette limitation technique de Wine.

## 🤝 Contribution

Les contributions sont les bienvenues ! 

1. Forkez le projet
2. Créez une branche (`git checkout -b feature/amelioration`)
3. Committez vos changements (`git commit -m 'Ajout fonctionnalité'`)
4. Pushez vers la branche (`git push origin feature/amelioration`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce **wrapper macOS** est sous licence MIT - voir [LICENSE](LICENSE) pour les détails.

**PAC 2024 lui-même** est soumis aux [termes généraux de axes4](https://pac.pdf-accessibility.org/en/resources/general-terms).

## 🙏 Remerciements

- **axes4 GmbH** - Développeurs de PAC
  - Site officiel : https://pac.pdf-accessibility.org/
  - Support : https://support.axes4.com/
- **Wine HQ** - Couche de compatibilité Windows
- **Whisky** - Inspiration pour l'interface Wine

## 📞 Support

- 🐛 **Bugs du wrapper** : [Ouvrir une issue](https://github.com/Altorru/pac-2024-mac/issues)
- 📚 **Documentation PAC** : [Documentation officielle](https://pac.pdf-accessibility.org/en/resources)
- 💬 **Support PAC** : [axes4 Support](https://support.axes4.com/)

## ⚖️ Disclaimer

Ce projet n'est **pas affilié, approuvé ou sponsorisé** par axes4 GmbH. Il s'agit d'un projet communautaire indépendant visant à faciliter l'utilisation de PAC sur macOS.

---

<div align="center">

**Fait avec ❤️ pour la communauté de l'accessibilité**

[⬆ Retour en haut](#-pac-2024-for-macos)

</div>
