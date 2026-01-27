# Doc Scanner

Une application Flutter multiplateforme pour scanner des documents, générer des PDFs, et organiser vos fichiers.

## Features

- 📷 **Scan de documents** : Capture via caméra avec détection automatique des bords
- 🖼️ **Import d'images** : Importation depuis la galerie
- 📄 **Génération PDF** : Conversion d'images en PDF multi-pages
- 📁 **Gestion de dossiers** : Organisation automatique et manuelle
- 🎨 **Filtres et édition** : Noir & blanc, amélioration, rotation
- 🔍 **OCR** : Reconnaissance de texte dans les documents
- 🌓 **Dark Mode** : Support des thèmes clair et sombre
- 📤 **Partage** : Export vers stockage local et partage via apps

## Architecture

Le projet utilise **Clean Architecture** avec les couches suivantes :
- **Presentation Layer** : UI (Widgets) + State Management (Riverpod)
- **Domain Layer** : Use Cases + Entities + Repository Interfaces
- **Data Layer** : Repository Implementations + Data Sources + Models

## Technologies

- **Framework** : Flutter 3.x
- **State Management** : Riverpod 2.x
- **Database** : Hive (NoSQL)
- **Camera** : camera package
- **Edge Detection** : edge_detection
- **PDF Generation** : pdf & printing
- **OCR** : google_mlkit_text_recognition
- **Image Processing** : image & image_cropper

## Installation

1. Cloner le repository :
```bash
git clone <repository-url>
cd doc_scanner
```

2. Installer les dépendances :
```bash
flutter pub get
```

3. Générer le code (si nécessaire) :
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Lancer l'application :
```bash
flutter run
```

## Permissions

### Android
- `CAMERA` : Pour scanner des documents
- `READ_EXTERNAL_STORAGE` : Pour importer des images
- `WRITE_EXTERNAL_STORAGE` : Pour sauvegarder les documents

### iOS
- `NSCameraUsageDescription` : Accès caméra pour scanner
- `NSPhotoLibraryUsageDescription` : Accès galerie pour importer
- `NSPhotoLibraryAddUsageDescription` : Sauvegarde dans la galerie

## Structure du projet

```
doc_scanner/
├── lib/
│   ├── core/           # Configurations, thèmes, constantes
│   ├── features/       # Modules fonctionnels
│   │   ├── camera/     # Scan et capture
│   │   ├── documents/  # Gestion documents
│   │   ├── folders/    # Gestion dossiers
│   │   └── pdf/        # Génération PDF
│   └── main.dart
├── assets/             # Images et icônes
└── test/              # Tests unitaires et widgets
```

## Contribution

Les contributions sont les bienvenues ! Veuillez créer une issue ou une pull request.

## License

MIT License - voir le fichier LICENSE pour plus de détails.
