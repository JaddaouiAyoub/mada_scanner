# Mada Scanner

Mada Scanner est une application mobile complète de numérisation de documents, développée avec Flutter. Elle permet de scanner, organiser, améliorer et partager vos documents en toute simplicité.

## ✨ Fonctionnalités Principales

### 📷 Numérisation Intelligente
- **Capture Avancée** : Utilise la caméra avec détection automatique des bords du document.
- **Import Flexible** : Import d'une ou plusieurs images depuis la galerie.
- **Mode Original par Défaut** : Les scans conservent leur qualité originale sans filtre automatique agressif.

### 🎨 Édition et Retouche
- **Écran de vérification** : Carrousel des pages avec une bande de miniatures ; **réorganisez les pages** par appui long + glisser.
- **Recadrage & rotation** : L'outil de recadrage s'ouvre directement, avec un thème sombre assorti à l'application.
- **Filtres avec aperçu** : Chaque filtre est prévisualisé sur la page avant d'être appliqué :
    - Original (Par défaut)
    - Noir & Blanc (Pour le texte net)
    - Niveaux de gris
    - Magique (Amélioration automatique du contraste et des couleurs)
- **Ajout de pages** : Ajoutez des pages depuis la caméra ou la galerie à tout moment.

### 📁 Organisation et Gestion
- **Dossiers en couleur** : Créez, renommez et supprimez des dossiers, avec une couleur au choix parmi 8.
- **Favoris** : Marquez vos documents importants pour un accès rapide.
- **Recherche** : Recherche instantanée intégrée à l'accueil.
- **Récents** : Les derniers documents sont affichés sur l'accueil et dans un onglet dédié.

### 📄 Consultation, Export et Partage
- **Visionneuse** : Zoom par pincement, navigation par miniatures, actions Modifier / Partager / Supprimer.
- **Génération PDF** : Convertissez vos scans (page unique ou multiple) en fichier PDF, avec un nom proposé automatiquement.
- **Partage Natif** : Partagez vos PDF via WhatsApp, Email, Drive, etc.

---

## 🎨 Design

L'interface a été entièrement repensée autour de l'identité visuelle du logo.

- **Material 3** : barre de navigation moderne (Accueil, Récents, Favoris, Paramètres) et bouton « Scanner » flottant toujours accessible.
- **Palette de marque** : bleu royal (`#1E5EFF`) et bleu ciel (`#38BDF8`), définie dans `lib/core/themes/app_theme.dart` (`AppColors`).
- **Thèmes clair et sombre** soignés, avec un mode « Système » ; typographie **Inter**.
- **Accueil en tableau de bord** : carte « Numériser un document », grille de dossiers et documents récents.
- **Cartes de documents** avec la miniature réelle de la première page, le nombre de pages et la date.
- **Composants partagés** : états vides illustrés, feuilles d'actions en bas d'écran, dialogues de confirmation pour les suppressions.
- **Langues** : tous les écrans sont traduits en Français et en Anglais.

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
git clone https://github.com/JaddaouiAyoub/mada_scanner.git
cd mada_scanner

# 2. Installer les dépendances
flutter pub get

# 3. Générer les adaptateurs Hive (si nécessaire)
dart run build_runner build --delete-conflicting-outputs
```

### 📦 Compilation Release (Android)

#### 1. Signature
Les builds release sont signés avec votre propre clé. Créez le fichier `android/key.properties` (ignoré par git) :
```properties
storePassword=<mot de passe du keystore>
keyPassword=<mot de passe de la clé>
keyAlias=upload
storeFile=upload-keystore.jks
```
Le fichier `upload-keystore.jks` doit se trouver dans `android/app/` (lui aussi ignoré par git).

#### 2. Build
**APK universel (à partager et installer directement) :**
```bash
flutter build apk --release
```

**APK plus légers, un par architecture (arm64, armeabi-v7a, x86_64) :**
```bash
flutter build apk --release --split-per-abi
```

**AppBundle (Play Store) :**
```bash
flutter build appbundle --release
```

Les fichiers générés se trouvent dans `build/app/outputs/flutter-apk/` (ou `build/app/outputs/bundle/release/` pour l'AppBundle).

> L'option `--no-tree-shake-icons` n'est plus nécessaire : les icônes des dossiers sont désormais résolues vers des constantes.

---

## 📂 Structure du Code
```
lib/
├── core/
│   ├── themes/       # Thème clair/sombre et palette (AppColors)
│   ├── widgets/      # Composants partagés (cartes de documents, états vides…)
│   ├── utils/        # Traductions, flux de scan, helpers d'interface
│   ├── providers/    # Providers Riverpod
│   └── services/     # Filtres d'image
├── features/
│   ├── camera/       # Scanner et recadrage
│   ├── documents/    # Liste, consultation, vérification et enregistrement
│   └── folders/      # Accueil, dossiers, favoris et paramètres
└── main.dart         # Point d'entrée
```

## 📝 License
Projet privé - Tous droits réservés.
