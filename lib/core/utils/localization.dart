import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:doc_scanner/core/providers/settings_providers.dart';

final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  final langCode = ref.watch(languageProvider);
  return AppLocalizations(langCode);
});

class AppLocalizations {
  final String langCode;
  AppLocalizations(this.langCode);

  static const Map<String, Map<String, String>> _values = {
    'fr': {
      'app_title': 'Mada Scanner',
      'folders': 'Dossiers',
      'recent': 'Récents',
      'favorites': 'Favoris',
      'settings': 'Paramètres',
      'search_hint': 'Rechercher...',
      'no_recent_docs': 'Aucun document récent',
      'no_favorites': 'Aucun favori pour le moment',
      'no_results': 'Aucun document correspondant',
      'theme': 'Thème',
      'language': 'Langue',
      'about': 'À propos',
      'new_folder': 'Nouveau Dossier',
      'all_scans': 'Tous les scans',
      'delete': 'Supprimer',
      'rename': 'Renommer',
      'cancel': 'Annuler',
      'create': 'Créer',
      'save': 'Enregistrer',
      'scan_with_camera': 'Scanner avec l\'appareil',
      'import_from_gallery': 'Importer depuis la galerie',
      'theme_system': 'Système',
      'theme_light': 'Clair',
      'theme_dark': 'Sombre',
      'choose_theme': 'Choisir le thème',
      'choose_language': 'Choisir la langue',
      'about_desc': 'Une application de scan de documents puissante et simple.',
      'developed_by': 'Développé par Ayoub Jaddaoui',
      'error_docs': 'Erreur lors du chargement des documents',
      'error_folders': 'Erreur lors du chargement des dossiers',
      'documents_count': 'documents',
      'at_time': 'à',
    },
    'en': {
      'app_title': 'Mada Scanner',
      'folders': 'Folders',
      'recent': 'Recent',
      'favorites': 'Favorites',
      'settings': 'Settings',
      'search_hint': 'Search...',
      'no_recent_docs': 'No recent documents',
      'no_favorites': 'No favorites yet',
      'no_results': 'No matching documents',
      'theme': 'Theme',
      'language': 'Language',
      'about': 'About',
      'new_folder': 'New Folder',
      'all_scans': 'All scans',
      'delete': 'Delete',
      'rename': 'Rename',
      'cancel': 'Cancel',
      'create': 'Create',
      'save': 'Save',
      'scan_with_camera': 'Scan with Camera',
      'import_from_gallery': 'Import from Gallery',
      'theme_system': 'System',
      'theme_light': 'Light',
      'theme_dark': 'Dark',
      'choose_theme': 'Choose theme',
      'choose_language': 'Choose language',
      'about_desc': 'A powerful and simple document scanning application.',
      'developed_by': 'Developed by Ayoub Jaddaoui',
      'error_docs': 'Error loading documents',
      'error_folders': 'Error loading folders',
      'documents_count': 'documents',
      'at_time': 'at',
    },
  };

  String translate(String key) {
    return _values[langCode]?[key] ?? _values['en']?[key] ?? key;
  }
}
