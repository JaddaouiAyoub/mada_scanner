import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/folder.dart';

part 'folder_model.g.dart';

@HiveType(typeId: 2)
class FolderModel extends Folder {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final int colorValue; // Store color as int for Hive
  @HiveField(3)
  final int iconCodePoint; // Store icon data
  @HiveField(4)
  final String? iconFontFamily;
  @HiveField(5)
  final String? iconFontPackage;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final int documentCount;

  const FolderModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    this.iconFontFamily,
    this.iconFontPackage,
    required this.createdAt,
    this.documentCount = 0,
  }) : super(
         id: id,
         name: name,
         color: const Color(
           0xFF2196F3,
         ), // Placeholder, will override in factory
         icon: const IconData(
           0xe2a3,
           fontFamily: 'MaterialIcons',
         ), // Placeholder
         createdAt: createdAt,
         documentCount: documentCount,
       );

  @override
  Color get color => Color(colorValue);

  @override
  IconData get icon {
    return IconData(
      iconCodePoint,
      fontFamily: iconFontFamily ?? 'MaterialIcons',
    );
  }

  factory FolderModel.fromEntity(Folder folder) {
    return FolderModel(
      id: folder.id,
      name: folder.name,
      colorValue: folder.color.value,
      iconCodePoint: folder.icon.codePoint,
      iconFontFamily: folder.icon.fontFamily,
      iconFontPackage: folder.icon.fontPackage,
      createdAt: folder.createdAt,
      documentCount: folder.documentCount,
    );
  }
}
