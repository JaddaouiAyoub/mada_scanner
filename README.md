# Mada Scanner

Mada Scanner est une application mobile complète de numérisation de documents, développée avec Flutter. Elle permet de scanner, organiser, améliorer et partager vos documents en toute simplicité.

## ✨ Fonctionnalités Principales

### 📷 Numérisation Intelligente
- **Capture Avancée** : Utilise la caméra avec détection automatique des bords du document.
- **Import Flexible** : Import possible depuis la galerie d'images.
- **Mode Original par Défaut** : Les scans conservent leur qualité originale sans filtre automatique agressif.

### 🎨 Édition et Retouche
- **Recadrage Manuel** : Ajustez les coins du document scanné pour une perspective parfaite.
- **Filtres d'Amélioration** :
    - Original (Par défaut)
    - Noir & Blanc (Pour le texte net)
    - Niveaux de gris
    - Magic (Amélioration automatique du contraste et des couleurs)
- **Rotation** : Rotation des pages à 90°.

### 📁 Organisation et Gestion
- **Dossiers Personnalisés** : Créez, renommez et organisez vos scans dans des dossiers.
- **Favoris** : Marquez vos documents importants pour un accès rapide.
- **Recherche** : Barre de recherche intuitive avec support des thèmes clair/sombre.
- **Historique** : Accès rapide aux documents récents.

### 📄 Export et Partage
- **Génération PDF** : Convertissez vos scans (page unique ou multiple) en fichier PDF.
- **Partage Natif** : Partagez les fichiers PDF ou images via WhatsApp, Email, Drive, etc.

### ⚙️ Paramètres et UI
- **Thèmes** : Support complet du **Dark Mode** et **Light Mode**.
- **Langues** : Support multilingue (Français/Anglais).

---

## 🛠️ Technologies Utilisées

Ce projet est construit sur une architecture robuste et moderne :

- **Framework** : [Flutter](https://flutter.dev) (Dart)
- **Architecture** : Clean Architecture (Presentation, Domain, Data)
- **Gestion d'État** : [Riverpod](https://riverpod.dev)
- **Base de Données Locale** : [Hive](https://docs.hivedb.dev/) (NoSQL, rapide et léger)
- **Scanning & OCR** :
    - `google_mlkit_document_scanner` (via un fork personnalisé de `flutter_doc_scanner` pour un contrôle précis).
    - `google_mlkit_text_recognition` pour l'OCR.
- **Traitement d'Image** : `image`, `image_cropper`.
- **Génération PDF** : `pdf`, `printing`.

---

## 🚀 Guide d'Installation et Compilation

### Prérequis
- Flutter SDK installé
- Android Studio / Xcode

### Installation
```bash
# 1. Cloner le projet
git clone <votre-repo>
cd doc_scanner

# 2. Installer les dépendances
flutter pub get

# 3. Générer les adaptateurs Hive (si nécessaire)
dart run build_runner build --delete-conflicting-outputs
```

### ⚠️ Compilation Release (Android)

Pour compiler l'APK ou l'AppBundle en mode Release, vous **DEVEZ** utiliser l'option `--no-tree-shake-icons`.
Cela est nécessaire car l'application stocke les icônes des dossiers dynamiquement dans la base de données, ce qui empêche le compilateur de savoir quelles icônes peuvent être supprimées en toute sécurité.

**Commande pour générer un AppBundle (Play Store) :**
```bash
flutter build appbundle --release --no-tree-shake-icons
```

**Commande pour générer un APK :**
```bash
flutter build apk --release --no-tree-shake-icons
```
*Si vous oubliez cette option, la compilation échouera avec une erreur "Avoid non-constant invocations of IconData".*

---

## 📂 Structure du Code
```
lib/
├── core/           # Widgets partagés, thèmes, utilitaires
├── features/       # Fonctionnalités modularisées
│   ├── camera/     # Logique de scan
│   ├── documents/  # Gestion des documents & images
│   ├── folders/    # Gestion des dossiers
│   └── ...
└── main.dart       # Point d'entrée
```

## 📝 License
Projet privé - Tous droits réservés.
