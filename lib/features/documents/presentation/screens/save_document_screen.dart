import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../../core/providers/repository_providers.dart';
import '../../domain/entities/document.dart';
import '../../domain/entities/document_page.dart';
import '../../../../features/folders/presentation/screens/home_screen.dart'
    show showFolderEditor;
import '../../../../core/themes/app_theme.dart';
import '../../../../core/utils/localization.dart';
import '../../../../core/utils/path_utils.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/app_widgets.dart';

class SaveDocumentScreen extends ConsumerStatefulWidget {
  final List<String> imagePaths;
  final String? documentId;
  final String? initialName;
  final String? initialFolderId;
  final bool initialIsFavorite;

  const SaveDocumentScreen({
    super.key,
    required this.imagePaths,
    this.documentId,
    this.initialName,
    this.initialFolderId,
    this.initialIsFavorite = false,
  });

  @override
  ConsumerState<SaveDocumentScreen> createState() => _SaveDocumentScreenState();
}

class _SaveDocumentScreenState extends ConsumerState<SaveDocumentScreen> {
  final _nameController = TextEditingController();
  bool _isSaving = false;

  // Folder & Favorites
  String? _selectedFolderId;
  bool _isFavorite = false;

  // TODO: Add folder selection
  // TODO: Add favorites toggle

  @override
  void initState() {
    super.initState();
    _nameController.text =
        widget.initialName ??
        'Scan ${DateFormat('dd-MM-yyyy HH.mm').format(DateTime.now())}';
    _selectedFolderId = widget.initialFolderId ?? 'root';
    _isFavorite = widget.initialIsFavorite;
  }

  Future<void> _createNewFolder() async {
    final id = await showFolderEditor(context, ref);
    if (id != null && mounted) setState(() => _selectedFolderId = id);
  }

  Future<void> _save() async {
    debugPrint(
      "DEBUG: [SaveDocumentScreen] _save button pressed. Name: ${_nameController.text}",
    );
    if (_nameController.text.trim().isEmpty) {
      debugPrint("DEBUG: [SaveDocumentScreen] Name is empty. Aborting.");
      return;
    }

    setState(() => _isSaving = true);

    try {
      debugPrint("DEBUG: [SaveDocumentScreen] Reading repositories...");
      final docRepo = ref.read(documentRepositoryProvider);
      final pdfRepo = ref.read(pdfRepositoryProvider);

      final appDir = await getApplicationDocumentsDirectory();
      final pdfPath = p.join(
        appDir.path,
        '${_nameController.text.trim().replaceAll(RegExp(r'[^\w\-]+'), '_')}.pdf',
      );
      debugPrint("DEBUG: [SaveDocumentScreen] Target PDF path: $pdfPath");

      // 1. Generate PDF
      debugPrint(
        "DEBUG: [SaveDocumentScreen] Generating PDF from ${widget.imagePaths.length} images...",
      );
      final pdfResult = await pdfRepo.generatePdf(widget.imagePaths, pdfPath);

      await pdfResult.fold(
        (failure) async {
          debugPrint(
            "DEBUG: [SaveDocumentScreen] PDF generation failed: ${failure.message}",
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur PDF: ${failure.message}')),
            );
          }
        },
        (path) async {
          debugPrint(
            "DEBUG: [SaveDocumentScreen] PDF generated successfully at: $path",
          );
          // 2. Create Document Entity
          final docId = widget.documentId ?? const Uuid().v4();
          final now = DateTime.now();

          // Create Pages
          final pages = widget.imagePaths.asMap().entries.map((entry) {
            return DocumentPage(
              id: const Uuid().v4(),
              imagePath: PathUtils.normalizePath(entry.value),
              order: entry.key,
              createdAt: now,
            );
          }).toList();

          final document = Document(
            id: docId,
            name: _nameController.text.trim(),
            pages: pages,
            folderId: _selectedFolderId ?? 'root',
            isFavorite: _isFavorite,
            createdAt: now,
            modifiedAt: now,
            pdfPath: path,
          );
          debugPrint(
            "DEBUG: [SaveDocumentScreen] Created Document entity: ${document.id} with ${pages.length} pages and PDF path: $path",
          );

          // 3. Save to Hive
          debugPrint("DEBUG: [SaveDocumentScreen] Saving to Hive...");
          final saveResult = await docRepo.saveDocument(document);

          saveResult.fold(
            (failure) {
              debugPrint(
                "DEBUG: [SaveDocumentScreen] Hive save failed: ${failure.message}",
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erreur Stockage: ${failure.message}'),
                  ),
                );
              }
            },
            (_) {
              debugPrint("DEBUG: [SaveDocumentScreen] Hive save success!");
              if (mounted) {
                UIHelpers.showSnackBar(
                  context,
                  ref.read(appLocalizationsProvider).translate('saved'),
                );
                // Go back to home
                debugPrint("DEBUG: [SaveDocumentScreen] Popping back to home.");
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          );
        },
      );
    } catch (e) {
      debugPrint(
        "DEBUG: [SaveDocumentScreen] Unexpected error during save: $e",
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur inattendue: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _shareDocument() async {
    if (widget.imagePaths.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final pdfRepo = ref.read(pdfRepositoryProvider);
      final cacheDir = await getTemporaryDirectory();
      final tempPdfPath = p.join(
        cacheDir.path,
        '${_nameController.text.trim().replaceAll(RegExp(r'[^\w\-]+'), '_')}_share.pdf',
      );

      final pdfResult = await pdfRepo.generatePdf(
        widget.imagePaths,
        tempPdfPath,
      );

      await pdfResult.fold(
        (failure) async {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erreur PDF: ${failure.message}')),
            );
          }
        },
        (path) async {
          await pdfRepo.sharePdf(path);
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final paths = widget.imagePaths;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.translate('save_document'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  // Pages preview
                  SizedBox(
                    height: 170,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: paths.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, i) => Stack(
                        children: [
                          Container(
                            width: 124,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(
                              File(PathUtils.normalizePath(paths[i])),
                              fit: BoxFit.cover,
                              height: double.infinity,
                              cacheWidth: 372,
                            ),
                          ),
                          Positioned(
                            left: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.pageCount(paths.length),
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  _Label(l10n.translate('document_name')),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.description_outlined),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _nameController.clear,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  _Label(l10n.translate('folder')),
                  Consumer(
                    builder: (context, ref, _) {
                      final folders =
                          ref.watch(foldersStreamProvider).value ?? const [];
                      final exists =
                          _selectedFolderId == 'root' ||
                          folders.any((f) => f.id == _selectedFolderId);
                      return Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: exists ? _selectedFolderId : 'root',
                              key: ValueKey(
                                '${folders.length}-$_selectedFolderId',
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMd,
                              ),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.folder_outlined),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'root',
                                  child: Text(l10n.translate('all_scans')),
                                ),
                                ...folders.map(
                                  (f) => DropdownMenuItem(
                                    value: f.id,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          size: 10,
                                          color: f.color,
                                        ),
                                        const SizedBox(width: 10),
                                        Flexible(
                                          child: Text(
                                            f.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              onChanged: (v) =>
                                  setState(() => _selectedFolderId = v),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 56,
                            width: 56,
                            child: IconButton.filledTonal(
                              onPressed: _createNewFolder,
                              tooltip: l10n.translate('new_folder'),
                              icon: const Icon(Icons.create_new_folder_outlined),
                              style: IconButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusMd,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  Card(
                    child: SwitchListTile(
                      value: _isFavorite,
                      onChanged: (v) => setState(() => _isFavorite = v),
                      secondary: const IconBadge(
                        icon: Icons.favorite_rounded,
                        color: AppColors.favorite,
                        size: 40,
                      ),
                      title: Text(
                        l10n.translate('add_to_favorites'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : _shareDocument,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(Icons.ios_share_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded),
                      label: Text(l10n.translate('save_pdf')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}
