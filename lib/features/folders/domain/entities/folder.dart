import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Entity representing a folder/board for organizing documents
class Folder extends Equatable {
  final String id;
  final String name;
  final Color color;
  final IconData icon;
  final DateTime createdAt;
  final int documentCount;

  const Folder({
    required this.id,
    required this.name,
    this.color = Colors.blue,
    this.icon = Icons.folder,
    required this.createdAt,
    this.documentCount = 0,
  });

  Folder copyWith({
    String? id,
    String? name,
    Color? color,
    IconData? icon,
    DateTime? createdAt,
    int? documentCount,
  }) {
    return Folder(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      documentCount: documentCount ?? this.documentCount,
    );
  }

  @override
  List<Object?> get props => [id, name, color, icon, createdAt, documentCount];
}
