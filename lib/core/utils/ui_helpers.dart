import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../features/documents/domain/entities/document.dart';
import '../../core/providers/repository_providers.dart';

class UIHelpers {
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
      ),
    );
  }

  static void showDocumentActions({
    required BuildContext context,
    required WidgetRef ref,
    required Document document,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              document.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              document.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: document.isFavorite ? Colors.red : null,
            ),
            title: Text(
              document.isFavorite
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
            ),
            onTap: () async {
              Navigator.pop(context);
              final updatedDoc = document.copyWith(
                isFavorite: !document.isFavorite,
              );
              await ref
                  .read(documentRepositoryProvider)
                  .updateDocument(updatedDoc);
            },
          ),
          ListTile(
            leading: const Icon(Icons.drive_file_move_outlined),
            title: const Text('Déplacer vers un dossier'),
            onTap: () {
              Navigator.pop(context);
              _showFolderPicker(context, ref, document);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('Partager le PDF'),
            onTap: () async {
              Navigator.pop(context);
              _shareDocument(context, ref, document);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _showDeleteConfirmation(context, ref, document);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  static void _showFolderPicker(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) {
    final foldersAsync = ref.read(foldersStreamProvider);

    foldersAsync.whenData((folders) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Choisir un dossier',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    leading: const Icon(Icons.all_inbox),
                    title: const Text('Tous les scans (Racine)'),
                    trailing: document.folderId == 'root'
                        ? const Icon(Icons.check, color: Colors.blue)
                        : null,
                    onTap: () async {
                      Navigator.pop(context);
                      final updatedDoc = document.copyWith(folderId: 'root');
                      await ref
                          .read(documentRepositoryProvider)
                          .updateDocument(updatedDoc);
                    },
                  ),
                  ...folders.map(
                    (folder) => ListTile(
                      leading: const Icon(Icons.folder),
                      title: Text(folder.name),
                      trailing: document.folderId == folder.id
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () async {
                        Navigator.pop(context);
                        final updatedDoc = document.copyWith(
                          folderId: folder.id,
                        );
                        await ref
                            .read(documentRepositoryProvider)
                            .updateDocument(updatedDoc);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    });
  }

  static Future<void> _shareDocument(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      final pdfRepo = ref.read(pdfRepositoryProvider);
      String? pdfPath = document.pdfPath;

      if (pdfPath == null || !await File(pdfPath).exists()) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text("Génération du PDF pour le partage...")),
        );

        final tempDir = await getTemporaryDirectory();
        final fileName = "${document.name.replaceAll(' ', '_')}_share.pdf";
        final tempPdfPath = p.join(tempDir.path, fileName);

        final imagePaths = document.pages.map((p) => p.imagePath).toList();
        final result = await pdfRepo.generatePdf(imagePaths, tempPdfPath);

        await result.fold(
          (failure) async => scaffoldMessenger.showSnackBar(
            SnackBar(content: Text("Erreur: ${failure.message}")),
          ),
          (path) async => await pdfRepo.sharePdf(path),
        );
      } else {
        await pdfRepo.sharePdf(pdfPath);
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text("Erreur lors du partage: $e")),
      );
    }
  }

  static void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le document ?"),
        content: Text(
          "Êtes-vous sûr de vouloir supprimer '${document.name}' ? Cette action est irréversible.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(documentRepositoryProvider)
                  .deleteDocument(document.id);
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
