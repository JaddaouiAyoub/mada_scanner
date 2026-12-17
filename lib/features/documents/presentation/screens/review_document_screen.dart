import 'dart:io';
import 'package:flutter/material.dart';
import 'package:doc_scanner/features/camera/presentation/screens/crop_screen.dart';
import 'package:doc_scanner/features/documents/presentation/screens/save_document_screen.dart';
import 'package:doc_scanner/core/services/image_filter_service.dart';
import 'package:doc_scanner/core/themes/app_theme.dart';
import 'package:doc_scanner/core/utils/localization.dart';
import 'package:doc_scanner/core/utils/path_utils.dart';
import 'package:doc_scanner/core/utils/scan_flow.dart';
import 'package:doc_scanner/core/widgets/app_widgets.dart';

class ReviewDocumentScreen extends StatefulWidget {
  final List<String> initialImagePaths;
  final String? documentId;
  final String? initialName;
  final String? initialFolderId;
  final bool initialIsFavorite;

  const ReviewDocumentScreen({
    super.key,
    required this.initialImagePaths,
    this.documentId,
    this.initialName,
    this.initialFolderId,
    this.initialIsFavorite = false,
  });

  @override
  State<ReviewDocumentScreen> createState() => _ReviewDocumentScreenState();
}

class _ReviewDocumentScreenState extends State<ReviewDocumentScreen> {
  late List<String> _imagePaths;
  final PageController _pageController = PageController(viewportFraction: 0.86);
  int _currentIndex = 0;
  bool _busy = false;
  final ImageFilterService _filterService = ImageFilterService();

  @override
  void initState() {
    super.initState();
    _imagePaths = List.from(widget.initialImagePaths);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _jumpTo(int index, {bool animate = true}) {
    if (!_pageController.hasClients) return;
    if (animate) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      _pageController.jumpToPage(index);
    }
  }

  Future<void> _addPage() async {
    final navigator = Navigator.of(context);
    final source = await ScanFlow.pickSource(context);
    if (source == null) return;
    final paths = await ScanFlow.acquire(navigator, source);
    if (paths == null || !mounted) return;
    setState(() => _imagePaths.addAll(paths));
    Future.delayed(
      const Duration(milliseconds: 250),
      () => _jumpTo(_imagePaths.length - 1),
    );
  }

  Future<void> _cropPage(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CropScreen(imagePath: _imagePaths[index]),
      ),
    );
    if (result is String && mounted) {
      setState(() => _imagePaths[index] = result);
    }
  }

  Future<void> _applyFilter(int index) async {
    final currentPath = _imagePaths[index];

    final selected = await showModalBottomSheet<FilterType>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetTitle(ctx.tr('choose_filter')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final f in const [
                      (FilterType.original, 'filter_original', Icons.image_outlined),
                      (FilterType.bw, 'filter_bw', Icons.contrast_rounded),
                      (FilterType.grayscale, 'filter_gray', Icons.gradient_rounded),
                      (FilterType.magic, 'filter_magic', Icons.auto_awesome_rounded),
                    ])
                      Expanded(
                        child: _FilterPreview(
                          imagePath: currentPath,
                          type: f.$1,
                          label: ctx.tr(f.$2),
                          icon: f.$3,
                          onTap: () => Navigator.pop(ctx, f.$1),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final newPath = await _filterService.applyFilter(currentPath, selected);
      if (mounted) setState(() => _imagePaths[index] = newPath);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deletePage(int index) async {
    final ok = await showConfirmDialog(
      context,
      title: context.tr('delete_page_title'),
      message: context.tr('delete_page_msg'),
      confirmLabel: context.tr('delete'),
      cancelLabel: context.tr('cancel'),
    );
    if (!ok || !mounted) return;
    setState(() {
      _imagePaths.removeAt(index);
      if (_currentIndex >= _imagePaths.length) {
        _currentIndex = _imagePaths.isEmpty ? 0 : _imagePaths.length - 1;
      }
    });
    if (_imagePaths.isEmpty) Navigator.pop(context);
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _imagePaths.removeAt(oldIndex);
      _imagePaths.insert(newIndex, item);
      _currentIndex = newIndex;
    });
    _jumpTo(newIndex, animate: false);
  }

  void _onSave() {
    if (_imagePaths.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaveDocumentScreen(
          imagePaths: List.of(_imagePaths),
          documentId: widget.documentId,
          initialName: widget.initialName,
          initialFolderId: widget.initialFolderId,
          initialIsFavorite: widget.initialIsFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_imagePaths.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('review_title')),
            Text(
              context.l10n.pageCount(_imagePaths.length),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _busy ? null : _onSave,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              iconAlignment: IconAlignment.end,
              label: Text(context.tr('next')),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: isDark ? const Color(0xFF060914) : const Color(0xFFE6EAF2),
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _imagePaths.length,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemBuilder: (context, index) {
                      return AnimatedScale(
                        scale: _currentIndex == index ? 1.0 : 0.92,
                        duration: const Duration(milliseconds: 250),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 20,
                          ),
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(
                                    PathUtils.normalizePath(_imagePaths[index]),
                                  ),
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (_busy)
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusLg,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.6,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Text(context.tr('applying_filter')),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Thumbnails strip (long-press & drag to reorder)
          Container(
            height: 92,
            color: scheme.surface,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              itemCount: _imagePaths.length,
              onReorder: _onReorder,
              proxyDecorator: (child, _, _) =>
                  Material(color: Colors.transparent, child: child),
              footer: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: InkWell(
                  onTap: _addPage,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.5),
                        width: 1.4,
                      ),
                      color: scheme.primary.withValues(alpha: 0.06),
                    ),
                    child: Icon(Icons.add_rounded, color: scheme.primary),
                  ),
                ),
              ),
              itemBuilder: (context, i) {
                final selected = i == _currentIndex;
                return Padding(
                  key: ValueKey('${_imagePaths[i]}#$i'),
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _jumpTo(i),
                    child: Stack(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                              width: selected ? 2.2 : 1,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.file(
                            File(PathUtils.normalizePath(_imagePaths[i])),
                            fit: BoxFit.cover,
                            cacheWidth: 162,
                            height: double.infinity,
                            gaplessPlayback: true,
                          ),
                        ),
                        Positioned(
                          left: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? scheme.primary
                                  : Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    _ToolButton(
                      icon: Icons.add_a_photo_outlined,
                      label: context.tr('add_page'),
                      onTap: _busy ? null : _addPage,
                    ),
                    _ToolButton(
                      icon: Icons.crop_rounded,
                      label: context.tr('crop'),
                      onTap: _busy ? null : () => _cropPage(_currentIndex),
                    ),
                    _ToolButton(
                      icon: Icons.auto_fix_high_outlined,
                      label: context.tr('filter'),
                      onTap: _busy ? null : () => _applyFilter(_currentIndex),
                    ),
                    _ToolButton(
                      icon: Icons.delete_outline_rounded,
                      label: context.tr('delete'),
                      color: AppColors.danger,
                      onTap: _busy ? null : () => _deletePage(_currentIndex),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).colorScheme.onSurface;
    final c = onTap == null ? base.withValues(alpha: 0.35) : base;
    return Expanded(
      child: InkWell(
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
      ),
    );
  }
}

/// Filter option showing the page thumbnail with a cheap color-matrix preview.
class _FilterPreview extends StatelessWidget {
  final String imagePath;
  final FilterType type;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _FilterPreview({
    required this.imagePath,
    required this.type,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  static const _grayscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
  static const _bw = ColorFilter.matrix([
    0.8, 2.4, 0.3, 0, -330, //
    0.8, 2.4, 0.3, 0, -330, //
    0.8, 2.4, 0.3, 0, -330, //
    0, 0, 0, 1, 0,
  ]);
  static const _magic = ColorFilter.matrix([
    1.35, 0, 0, 0, -20, //
    0, 1.35, 0, 0, -20, //
    0, 0, 1.35, 0, -20, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    Widget img = Image.file(
      File(PathUtils.normalizePath(imagePath)),
      fit: BoxFit.cover,
      cacheWidth: 220,
      width: double.infinity,
      height: double.infinity,
    );
    final filter = switch (type) {
      FilterType.grayscale => _grayscale,
      FilterType.bw => _bw,
      FilterType.magic => _magic,
      FilterType.original => null,
    };
    if (filter != null) img = ColorFiltered(colorFilter: filter, child: img);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 0.75,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: img,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 14),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
