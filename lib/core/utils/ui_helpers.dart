import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../features/documents/domain/entities/document.dart';
import '../../core/providers/repository_providers.dart';
import '../themes/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'localization.dart';

class UIHelpers {
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: isError ? AppColors.danger : null,
        ),
      );
  }

  static void showDocumentActions({
    required BuildContext context,
    required WidgetRef ref,
    required Document document,
  }) {
    final l10n = ref.read(appLocalizationsProvider);
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Row(
                children: [
                  DocThumbnail(document: document, width: 44, height: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.name,
                          style: Theme.of(sheetContext).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${l10n.pageCount(document.pageCount)} · ${formatDocDate(document.modifiedAt)}',
                          style: Theme.of(sheetContext).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SheetOption(
              icon: document.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: AppColors.favorite,
              title: document.isFavorite
                  ? l10n.translate('remove_from_favorites')
                  : l10n.translate('add_to_favorites'),
              onTap: () async {
                Navigator.pop(sheetContext);
                await ref
                    .read(documentRepositoryProvider)
                    .updateDocument(
                      document.copyWith(isFavorite: !document.isFavorite),
                    );
              },
            ),
            SheetOption(
              icon: Icons.drive_file_move_outline,
              title: l10n.translate('move_to_folder'),
              onTap: () {
                Navigator.pop(sheetContext);
                _showFolderPicker(context, ref, document);
              },
            ),
            SheetOption(
              icon: Icons.ios_share_rounded,
              color: AppColors.success,
              title: l10n.translate('share_pdf'),
              onTap: () {
                Navigator.pop(sheetContext);
                shareDocument(context, ref, document);
              },
            ),
            SheetOption(
              icon: Icons.delete_outline_rounded,
              color: AppColors.danger,
              title: l10n.translate('delete'),
              onTap: () {
                Navigator.pop(sheetContext);
                confirmDeleteDocument(context, ref, document);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  static void _showFolderPicker(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) {
    final l10n = ref.read(appLocalizationsProvider);
    final folders = ref.read(foldersStreamProvider).value ?? const [];
    final primary = Theme.of(context).colorScheme.primary;

    Future<void> moveTo(BuildContext sheetContext, String folderId) async {
      Navigator.pop(sheetContext);
      await ref
          .read(documentRepositoryProvider)
          .updateDocument(document.copyWith(folderId: folderId));
    }

    Widget check(bool selected) => selected
        ? Icon(Icons.check_circle_rounded, color: primary)
        : const SizedBox.shrink();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTitle(l10n.translate('choose_folder')),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    SheetOption(
                      icon: Icons.all_inbox_rounded,
                      title: l10n.translate('root_folder'),
                      trailing: check(document.folderId == 'root'),
                      onTap: () => moveTo(sheetContext, 'root'),
                    ),
                    ...folders.map(
                      (folder) => SheetOption(
                        icon: Icons.folder_rounded,
                        color: folder.color,
                        title: folder.name,
                        trailing: check(document.folderId == folder.id),
                        onTap: () => moveTo(sheetContext, folder.id),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  /// Shares the document PDF, generating a temporary one if needed.
  static Future<void> shareDocument(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) async {
    final l10n = ref.read(appLocalizationsProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pdfRepo = ref.read(pdfRepositoryProvider);
      final pdfPath = document.pdfPath;

      if (pdfPath != null && await File(pdfPath).exists()) {
        await pdfRepo.sharePdf(pdfPath);
        return;
      }

      messenger.showSnackBar(
        SnackBar(content: Text(l10n.translate('generating_pdf'))),
      );
      final tempDir = await getTemporaryDirectory();
      final fileName =
          "${document.name.replaceAll(RegExp(r'[^\w\-]+'), '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf";
      final tempPdfPath = p.join(tempDir.path, fileName);
      final imagePaths = document.pages.map((pg) => pg.imagePath).toList();
      final result = await pdfRepo.generatePdf(imagePaths, tempPdfPath);
      messenger.hideCurrentSnackBar();

      await result.fold(
        (failure) async => messenger.showSnackBar(
          SnackBar(
            content: Text('${l10n.translate('error')}: ${failure.message}'),
            backgroundColor: AppColors.danger,
          ),
        ),
        (path) async => pdfRepo.sharePdf(path),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('${l10n.translate('error')}: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  static Future<bool> confirmDeleteDocument(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) async {
    final l10n = ref.read(appLocalizationsProvider);
    final ok = await showConfirmDialog(
      context,
      title: l10n.translate('delete_document_title'),
      message: '« ${document.name} »\n${l10n.translate('delete_document_msg')}',
      confirmLabel: l10n.translate('delete'),
      cancelLabel: l10n.translate('cancel'),
    );
    if (ok) {
      await ref.read(documentRepositoryProvider).deleteDocument(document.id);
    }
    return ok;
  }
}
