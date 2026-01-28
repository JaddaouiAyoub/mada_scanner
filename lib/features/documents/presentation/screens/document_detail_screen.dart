import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/document.dart';
import 'review_document_screen.dart';
import '../../../../core/utils/path_utils.dart';

class DocumentDetailScreen extends ConsumerStatefulWidget {
  final Document document;

  const DocumentDetailScreen({super.key, required this.document});

  @override
  ConsumerState<DocumentDetailScreen> createState() =>
      _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends ConsumerState<DocumentDetailScreen> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onEdit() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReviewDocumentScreen(
          initialImagePaths: widget.document.pages
              .map((p) => p.imagePath)
              .toList(),
          documentId: widget.document.id,
          initialName: widget.document.name,
          initialFolderId: widget.document.folderId,
          initialIsFavorite: widget.document.isFavorite,
        ),
      ),
    );
  }

  Future<void> _onShare() async {
    // TODO: Implement PDF generation for sharing if not already saved as PDF file available
    // For now, we reuse the PdfRepository to generate a temp PDF or use the one if we saved the path (we didn't save PDF path in Document entity yet, usually re-generate or store it)
    // Let's generate a temp one for sharing
    try {
      final pdfRepo = ref.read(pdfRepositoryProvider);
      // We don't have a temp path easily, let's just show a toast for now or implement properly
      // Actually user wants "Create and Share".
      // Existing code has logic in SaveDocumentScreen, but here we view existing doc.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Partage à implémenter (PDF Gen)")),
      );
    } catch (e) {
      // ...
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.document.pages;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.document.name),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _onEdit,
              tooltip: 'Modifier',
            ),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: _onShare,
              tooltip: 'Partager',
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.0),
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.file(
                        File(PathUtils.normalizePath(page.imagePath)),
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Page ${_currentIndex + 1} / ${pages.length}",
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
