import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/repository_providers.dart';
import '../../../../core/utils/localization.dart';
import '../../../../core/utils/scan_flow.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/document_tile.dart';

class DocumentsListScreen extends ConsumerWidget {
  final String? folderId;
  final String title;

  const DocumentsListScreen({
    super.key,
    this.folderId,
    this.title = 'Tous les scans',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final docsAsync = ref.watch(documentsStreamProvider);
    final docs =
        (docsAsync.value ?? const [])
            .where((d) => folderId == null || d.folderId == folderId)
            .toList()
          ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            Text(
              l10n.docCount(docs.length),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScanFlow.start(context),
        icon: const Icon(Icons.document_scanner_rounded),
        label: Text(
          l10n.translate('scan'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: docsAsync.when(
        data: (_) => docs.isEmpty
            ? EmptyState(
                icon: Icons.folder_open_rounded,
                title: l10n.translate('no_documents'),
                subtitle: l10n.translate('no_documents_sub'),
              )
            : DocumentListView(documents: docs),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.translate('error_docs'),
          subtitle: '$e',
        ),
      ),
    );
  }
}
