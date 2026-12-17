import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../features/camera/presentation/screens/camera_screen.dart';
import '../../features/documents/presentation/screens/review_document_screen.dart';
import '../themes/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'localization.dart';
import 'path_utils.dart';

enum ScanSource { camera, gallery }

/// Shared entry points for acquiring page images.
class ScanFlow {
  static Future<ScanSource?> pickSource(BuildContext context) {
    return showModalBottomSheet<ScanSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(ctx.tr('new_scan')),
            SheetOption(
              icon: Icons.document_scanner_rounded,
              title: ctx.tr('scan_with_camera'),
              subtitle: ctx.tr('scan_with_camera_sub'),
              onTap: () => Navigator.pop(ctx, ScanSource.camera),
            ),
            SheetOption(
              icon: Icons.photo_library_rounded,
              color: const Color(0xFF8B5CF6),
              title: ctx.tr('import_from_gallery'),
              subtitle: ctx.tr('import_from_gallery_sub'),
              onTap: () => Navigator.pop(ctx, ScanSource.gallery),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Acquires images from [source]; returns normalized paths or null.
  static Future<List<String>?> acquire(
    NavigatorState navigator,
    ScanSource source,
  ) async {
    List<String> paths = [];
    if (source == ScanSource.camera) {
      final result = await navigator.push(
        MaterialPageRoute(builder: (_) => const CameraScreen()),
      );
      if (result is List) {
        paths = result.map((e) => e.toString()).toList();
      } else if (result is String) {
        paths = [result];
      }
    } else {
      final images = await ImagePicker().pickMultiImage();
      paths = images.map((img) => img.path).toList();
    }
    if (paths.isEmpty) return null;
    return paths.map(PathUtils.normalizePath).toList();
  }

  /// Full flow: acquire images then open the review screen.
  static Future<void> start(BuildContext context, [ScanSource? source]) async {
    final navigator = Navigator.of(context);
    source ??= await pickSource(context);
    if (source == null) return;
    final paths = await acquire(navigator, source);
    if (paths == null) return;
    navigator.push(
      MaterialPageRoute(
        builder: (_) => ReviewDocumentScreen(initialImagePaths: paths),
      ),
    );
  }
}

/// Gradient hero card inviting the user to scan.
class ScanHeroCard extends StatelessWidget {
  const ScanHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 18,
            top: 18,
            child: Icon(
              Icons.document_scanner_rounded,
              size: 52,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 72),
                  child: Text(
                    context.tr('scan_document'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 60),
                  child: Text(
                    context.tr('scan_document_sub'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            ScanFlow.start(context, ScanSource.camera),
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: Text(context.tr('scan')),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () =>
                            ScanFlow.start(context, ScanSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded, size: 20),
                        label: Text(context.tr('import')),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
