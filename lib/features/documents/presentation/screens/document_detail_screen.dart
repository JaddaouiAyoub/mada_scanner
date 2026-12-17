import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/repository_providers.dart';
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/localization.dart';
import '../../../../core/utils/path_utils.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/document.dart';
import 'review_document_screen.dart';

class DocumentDetailScreen extends ConsumerStatefulWidget {
  final Document document;

  const DocumentDetailScreen({super.key, required this.document});

  @override
  ConsumerState<DocumentDetailScreen> createState() =>
      _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends ConsumerState<DocumentDetailScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Latest version of the document from storage (falls back to the initial one).
  Document get _doc {
    final docs = ref.watch(documentsStreamProvider).value;
    if (docs == null) return widget.document;
    for (final d in docs) {
      if (d.id == widget.document.id) return d;
    }
    return widget.document;
  }

  void _onEdit(Document doc) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewDocumentScreen(
          initialImagePaths: doc.pages.map((p) => p.imagePath).toList(),
          documentId: doc.id,
          initialName: doc.name,
          initialFolderId: doc.folderId,
          initialIsFavorite: doc.isFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final doc = _doc;
    final pages = doc.pages;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewerBg = isDark ? const Color(0xFF060914) : const Color(0xFFE6EAF2);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${l10n.pageCount(pages.length)} · ${formatDocDate(doc.modifiedAt)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.translate(
              doc.isFavorite ? 'remove_from_favorites' : 'add_to_favorites',
            ),
            icon: Icon(
              doc.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: doc.isFavorite ? AppColors.favorite : null,
            ),
            onPressed: () => ref
                .read(documentRepositoryProvider)
                .updateDocument(doc.copyWith(isFavorite: !doc.isFavorite)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: viewerBg,
              child: pages.isEmpty
                  ? EmptyState(
                      icon: Icons.description_outlined,
                      title: l10n.translate('no_documents'),
                    )
                  : Stack(
                      children: [
                        PageView.builder(
                          controller: _pageController,
                          itemCount: pages.length,
                          onPageChanged: (i) =>
                              setState(() => _currentIndex = i),
                          itemBuilder: (context, index) {
                            final image = Image.file(
                              File(
                                PathUtils.normalizePath(
                                  pages[index].imagePath,
                                ),
                              ),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.broken_image_outlined,
                                size: 48,
                              ),
                            );
                            return InteractiveViewer(
                              maxScale: 5,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  20,
                                  20,
                                  56,
                                ),
                                child: Center(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.18,
                                          ),
                                          blurRadius: 18,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: index == 0
                                          ? Hero(
                                              tag: 'doc-thumb-${doc.id}',
                                              child: image,
                                            )
                                          : image,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          bottom: 14,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_currentIndex + 1} / ${pages.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          if (pages.length > 1)
            Container(
              height: 84,
              color: scheme.surface,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                itemCount: pages.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final selected = i == _currentIndex;
                  return GestureDetector(
                    onTap: () => _pageController.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.outlineVariant,
                          width: selected ? 2.2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.file(
                        File(PathUtils.normalizePath(pages[i].imagePath)),
                        fit: BoxFit.cover,
                        cacheWidth: 144,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  );
                },
              ),
            ),
          _BottomActions(
            children: [
              _ActionButton(
                icon: Icons.edit_outlined,
                label: l10n.translate('edit'),
                onTap: () => _onEdit(doc),
              ),
              _ActionButton(
                icon: Icons.ios_share_rounded,
                label: l10n.translate('share'),
                onTap: () => UIHelpers.shareDocument(context, ref, doc),
              ),
              _ActionButton(
                icon: Icons.delete_outline_rounded,
                label: l10n.translate('delete'),
                color: AppColors.danger,
                onTap: () async {
                  final deleted = await UIHelpers.confirmDeleteDocument(
                    context,
                    ref,
                    doc,
                  );
                  if (deleted && context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final List<Widget> children;
  const _BottomActions({required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: children.map((c) => Expanded(child: c)).toList(),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
