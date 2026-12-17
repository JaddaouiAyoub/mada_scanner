import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/documents/domain/entities/document.dart';
import '../../features/documents/presentation/screens/document_detail_screen.dart';
import '../utils/localization.dart';
import '../utils/ui_helpers.dart';
import 'app_widgets.dart';
import 'favorite_button.dart';

/// Card row showing a document with its first-page thumbnail.
class DocumentTile extends ConsumerWidget {
  final Document document;
  const DocumentTile({super.key, required this.document});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    void openActions() => UIHelpers.showDocumentActions(
      context: context,
      ref: ref,
      document: document,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DocumentDetailScreen(document: document),
          ),
        ),
        onLongPress: openActions,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
          child: Row(
            children: [
              Hero(
                tag: 'doc-thumb-${document.id}',
                child: DocThumbnail(document: document),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.name,
                      style: text.titleSmall?.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _Chip(
                          icon: Icons.layers_outlined,
                          label: l10n.pageCount(document.pageCount),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            formatDocDate(document.modifiedAt),
                            style: text.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              FavoriteButton(document: document, size: 22),
              IconButton(
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onPressed: openActions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple sliver-friendly list of [DocumentTile]s.
class DocumentListView extends StatelessWidget {
  final List<Document> documents;
  final EdgeInsets padding;
  const DocumentListView({
    super.key,
    required this.documents,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 120),
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: documents.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => DocumentTile(document: documents[i]),
    );
  }
}
