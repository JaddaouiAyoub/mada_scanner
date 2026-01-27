import 'package:flutter/material.dart';

/// Filter types for document images
enum FilterType {
  original('Original'),
  blackAndWhite('Black & White'),
  grayscale('Grayscale'),
  enhanced('Enhanced'),
  magicColor('Magic Color');

  final String displayName;
  const FilterType(this.displayName);
}

/// App-wide constants
class AppConstants {
  // Folder IDs
  static const String defaultFolderId = 'default';
  static const String recentFolderId = 'recent';
  static const String favoritesFolderId = 'favorites';

  // Storage keys
  static const String documentsBox = 'documents';
  static const String foldersBox = 'folders';
  static const String settingsBox = 'settings';

  // File paths
  static const String documentsPath = 'documents';
  static const String pdfPath = 'pdfs';

  // Date formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // Image quality
  static const int imageQuality = 95;
  static const int thumbnailQuality = 70;
  static const int maxImageSize = 2048;

  // PDF settings
  static const double pdfPageWidth = 595; // A4 width in points
  static const double pdfPageHeight = 842; // A4 height in points

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Default folder colors
  static const List<Color> folderColors = [
    Color(0xFF2196F3), // Blue
    Color(0xFFE91E63), // Pink
    Color(0xFF4CAF50), // Green
    Color(0xFFFF9800), // Orange
    Color(0xFF9C27B0), // Purple
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFFEB3B), // Yellow
    Color(0xFFF44336), // Red
  ];

  // Default folder icons
  static const List<IconData> folderIcons = [
    Icons.folder,
    Icons.folder_special,
    Icons.work,
    Icons.school,
    Icons.home,
    Icons.business,
    Icons.star,
    Icons.favorite,
  ];
}
