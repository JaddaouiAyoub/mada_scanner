import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../features/camera/presentation/screens/camera_screen.dart';
import '../../../../features/documents/presentation/screens/review_document_screen.dart';
import '../../../../core/utils/path_utils.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/widgets/favorite_button.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../../features/documents/presentation/screens/documents_list_screen.dart';
import '../../../../features/documents/presentation/screens/document_detail_screen.dart';
import 'package:doc_scanner/core/providers/settings_providers.dart';
import 'package:doc_scanner/core/utils/localization.dart';
import '../../domain/entities/folder.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Widget> _screens = [
    const FoldersListView(),
    const RecentDocumentsView(),
    const FavoritesView(),
    const SettingsView(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: l10n.translate('search_hint'),
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(
                        context,
                      ).iconTheme.color?.withOpacity(0.7),
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(searchQueryProvider.notifier).state = '';
                      },
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                ),
              )
            : Text(l10n.translate('app_title')),
        actions: [
          if (!_isSearching)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
          if (_isSearching)
            TextButton(
              onPressed: () {
                setState(() {
                  _isSearching = false;
                  _searchController.clear();
                  ref.read(searchQueryProvider.notifier).state = '';
                });
              },
              child: Text(
                l10n.translate(
                  'cancel',
                ), // Ensure 'cancel' key exists, or use generic 'Annuler'/'Cancel'
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: _isSearching ? const SearchResultsView() : _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showScanOptions(context, ref);
        },
        label: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.folder),
            label: l10n.translate('folders'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: l10n.translate('recent'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.favorite),
            label: l10n.translate('favorites'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n.translate('settings'),
          ),
        ],
      ),
    );
  }

  void _showScanOptions(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(appLocalizationsProvider);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.translate('scan_with_camera')),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop(); // Close modal

                debugPrint("DEBUG: [HomeScreen] Navigating to CameraScreen...");
                Object? result;
                try {
                  result = await navigator.push(
                    MaterialPageRoute(
                      builder: (context) => const CameraScreen(),
                    ),
                  );
                } catch (e) {
                  debugPrint(
                    "DEBUG: [HomeScreen] Exception during Navigator.push(CameraScreen): $e",
                  );
                }

                debugPrint("DEBUG: [HomeScreen] Scanner returned: $result");
                if (result != null) {
                  List<String> imagePaths = [];
                  if (result is List) {
                    imagePaths = result.map((e) => e.toString()).toList();
                  } else if (result is String) {
                    imagePaths = [result];
                  }

                  if (imagePaths.isNotEmpty) {
                    final normalizedPaths = imagePaths
                        .map((p) => PathUtils.normalizePath(p))
                        .toList();

                    debugPrint(
                      "DEBUG: [HomeScreen] Navigating to ReviewDocumentScreen with ${normalizedPaths.length} images...",
                    );

                    // Import here to avoid top-level import issues if file not analyzed yet,
                    // actually better to add import at top, but for replace block efficiency:
                    // We will rely on the fact that ReviewDocumentScreen needs to be imported.
                    // Let's assume user will fix import or I'll add it in a separate block if needed.
                    // ... Wait, I should add the import.
                    // I will use multi_replace to add import.

                    navigator.push(
                      MaterialPageRoute(
                        builder: (context) => ReviewDocumentScreen(
                          initialImagePaths: normalizedPaths,
                        ),
                      ),
                    );
                  }
                } else {
                  debugPrint(
                    "DEBUG: [HomeScreen] No result from scanner (User cancelled?).",
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.translate('import_from_gallery')),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop(); // Close modal

                final ImagePicker picker = ImagePicker();
                final List<XFile> images = await picker.pickMultiImage();

                if (images.isNotEmpty) {
                  final normalizedPaths = images
                      .map((img) => PathUtils.normalizePath(img.path))
                      .toList();

                  navigator.push(
                    MaterialPageRoute(
                      builder: (context) => ReviewDocumentScreen(
                        initialImagePaths: normalizedPaths,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder widgets - to be implemented
class FoldersListView extends ConsumerWidget {
  const FoldersListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersStreamProvider);
    final docsAsync = ref.watch(documentsStreamProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    return foldersAsync.when(
      data: (folders) {
        return docsAsync.when(
          data: (docs) {
            // "Nouveau Dossier" + "Tous les scans" + user folders
            final allItems = [
              'add', // Représente le bouton d'ajout
              null, // Représente "Tous les scans"
              ...folders,
            ];

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];

                if (item == 'add') {
                  return _buildAddFolderCard(context, ref);
                }

                final isRoot = item == null;

                final String name = isRoot
                    ? l10n.translate('all_scans')
                    : (item as Folder).name;
                final String id = isRoot ? 'root' : (item as Folder).id;
                final int count = isRoot
                    ? docs.length
                    : docs.where((d) => d.folderId == id).length;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DocumentsListScreen(
                                folderId: isRoot ? null : id,
                                title: name,
                              ),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isRoot ? Icons.all_inbox : Icons.folder,
                                size: 48,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$count ${l10n.translate('documents_count')}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!isRoot)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, size: 20),
                            onSelected: (value) {
                              if (value == 'rename') {
                                _showRenameFolderDialog(
                                  context,
                                  ref,
                                  item as Folder,
                                  l10n,
                                );
                              } else if (value == 'delete') {
                                _showDeleteFolderConfirmation(
                                  context,
                                  ref,
                                  item as Folder,
                                  l10n,
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'rename',
                                child: Text(l10n.translate('rename')),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  l10n.translate('delete'),
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) =>
              Center(child: Text('${l10n.translate('error_docs')}: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) =>
          Center(child: Text('${l10n.translate('error_folders')}: $e')),
    );
  }

  Widget _buildAddFolderCard(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
          style: BorderStyle.solid,
        ),
      ),
      child: InkWell(
        onTap: () => _showCreateFolderDialog(context, ref),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.create_new_folder,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.translate('new_folder'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context, WidgetRef ref) {
    final l10n = ref.read(appLocalizationsProvider);
    _showFolderDialog(context, ref, l10n);
  }

  void _showRenameFolderDialog(
    BuildContext context,
    WidgetRef ref,
    Folder folder,
    AppLocalizations l10n,
  ) {
    _showFolderDialog(context, ref, l10n, existingFolder: folder);
  }

  void _showFolderDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    Folder? existingFolder,
  }) {
    final controller = TextEditingController(text: existingFolder?.name ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          existingFolder == null
              ? l10n.translate('new_folder')
              : l10n.translate('rename'),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.translate('new_folder')),
          textCapitalization: TextCapitalization.sentences,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                Navigator.pop(context);
                if (existingFolder == null) {
                  final folder = Folder(
                    id: const Uuid().v4(),
                    name: name,
                    createdAt: DateTime.now(),
                  );
                  await ref.read(folderRepositoryProvider).saveFolder(folder);
                } else {
                  final updatedFolder = existingFolder.copyWith(name: name);
                  await ref
                      .read(folderRepositoryProvider)
                      .saveFolder(updatedFolder);
                }
              }
            },
            child: Text(
              existingFolder == null
                  ? l10n.translate('create')
                  : l10n.translate('save'),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteFolderConfirmation(
    BuildContext context,
    WidgetRef ref,
    Folder folder,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('delete')),
        content: Text('${l10n.translate('delete')} "${folder.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // Move docs to root
              final docsAsync = ref.read(documentsStreamProvider);
              docsAsync.whenData((docs) async {
                final folderDocs = docs
                    .where((d) => d.folderId == folder.id)
                    .toList();
                for (final doc in folderDocs) {
                  final updatedDoc = doc.copyWith(folderId: 'root');
                  await ref
                      .read(documentRepositoryProvider)
                      .updateDocument(updatedDoc);
                }
              });

              // Delete folder
              await ref.read(folderRepositoryProvider).deleteFolder(folder.id);
            },
            child: Text(
              l10n.translate('delete'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class RecentDocumentsView extends ConsumerWidget {
  const RecentDocumentsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(recentDocumentsProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              searchQuery.isEmpty ? Icons.history : Icons.search_off,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              searchQuery.isEmpty
                  ? l10n.translate('no_recent_docs')
                  : l10n.translate('no_results'),
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text(doc.name),
            subtitle: Text(
              '${doc.createdAt.day}/${doc.createdAt.month} ${l10n.translate('at_time')} ${doc.createdAt.hour}:${doc.createdAt.minute.toString().padLeft(2, '0')}',
            ),
            trailing: FavoriteButton(document: doc),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DocumentDetailScreen(document: doc),
                ),
              );
            },
            onLongPress: () {
              UIHelpers.showDocumentActions(
                context: context,
                ref: ref,
                document: doc,
              );
            },
          ),
        );
      },
    );
  }
}

class FavoritesView extends ConsumerWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docsAsync = ref.watch(documentsStreamProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    return docsAsync.when(
      data: (docs) {
        final favorites = docs.where((doc) => doc.isFavorite).toList();

        if (favorites.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  l10n.translate('no_favorites'),
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final doc = favorites[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(doc.name),
                subtitle: Text(
                  '${doc.createdAt.day}/${doc.createdAt.month} ${l10n.translate('at_time')} ${doc.createdAt.hour}:${doc.createdAt.minute.toString().padLeft(2, '0')}',
                ),
                trailing: FavoriteButton(document: doc),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DocumentDetailScreen(document: doc),
                    ),
                  );
                },
                onLongPress: () {
                  UIHelpers.showDocumentActions(
                    context: context,
                    ref: ref,
                    document: doc,
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) =>
          Center(child: Text('${l10n.translate('error_docs')}: $e')),
    );
  }
}

class SearchResultsView extends ConsumerWidget {
  const SearchResultsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = ref.watch(filteredDocumentsProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    if (docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              '${l10n.translate('no_results')} "$searchQuery"',
              style: const TextStyle(fontSize: 18, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Sort by most recent
    final sortedDocs = List<Document>.from(docs);
    sortedDocs.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: sortedDocs.length,
      itemBuilder: (context, index) {
        final doc = sortedDocs[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text(doc.name),
            subtitle: Text(
              '${doc.createdAt.day}/${doc.createdAt.month} ${l10n.translate('at_time')} ${doc.createdAt.hour}:${doc.createdAt.minute.toString().padLeft(2, '0')}',
            ),
            trailing: FavoriteButton(document: doc),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DocumentDetailScreen(document: doc),
                ),
              );
            },
            onLongPress: () {
              UIHelpers.showDocumentActions(
                context: context,
                ref: ref,
                document: doc,
              );
            },
          ),
        );
      },
    );
  }
}

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(languageProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.palette),
          title: Text(l10n.translate('theme')),
          subtitle: Text(_getThemeName(themeMode, l10n)),
          onTap: () => _showThemeDialog(context, ref, themeMode, l10n),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.translate('language')),
          subtitle: Text(language == 'fr' ? 'Français' : 'English'),
          onTap: () => _showLanguageDialog(context, ref, language, l10n),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.info),
          title: Text(l10n.translate('about')),
          subtitle: const Text('Mada Scanner v1.0.0'),
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: l10n.translate('app_title'),
              applicationVersion: '1.0.0',
              applicationIcon: const Icon(Icons.document_scanner, size: 48),
              children: [
                Text(l10n.translate('about_desc')),
                const SizedBox(height: 12),
                Text(
                  l10n.translate('developed_by'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _getThemeName(ThemeMode mode, AppLocalizations l10n) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.translate('theme_system');
      case ThemeMode.light:
        return l10n.translate('theme_light');
      case ThemeMode.dark:
        return l10n.translate('theme_dark');
    }
  }

  void _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('choose_theme')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            return RadioListTile<ThemeMode>(
              title: Text(_getThemeName(mode, l10n)),
              value: mode,
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  ref.read(themeModeProvider.notifier).setThemeMode(value);
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    String current,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('choose_language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Français'),
              value: 'fr',
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  ref.read(languageProvider.notifier).setLanguage(value);
                  Navigator.pop(context);
                }
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: current,
              onChanged: (value) {
                if (value != null) {
                  ref.read(languageProvider.notifier).setLanguage(value);
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
