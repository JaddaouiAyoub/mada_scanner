import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:doc_scanner/core/providers/repository_providers.dart';
import 'package:doc_scanner/core/providers/settings_providers.dart';
import 'package:doc_scanner/core/themes/app_theme.dart';
import 'package:doc_scanner/core/utils/localization.dart';
import 'package:doc_scanner/core/utils/scan_flow.dart';
import 'package:doc_scanner/core/widgets/app_widgets.dart';
import 'package:doc_scanner/core/widgets/document_tile.dart';
import 'package:doc_scanner/features/documents/domain/entities/document.dart';
import 'package:doc_scanner/features/documents/presentation/screens/documents_list_screen.dart';
import '../../domain/entities/folder.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  void _goTo(int index) {
    ref.read(searchQueryProvider.notifier).state = '';
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);

    final screens = [
      DashboardView(onSeeAllRecent: () => _goTo(1)),
      const RecentDocumentsView(),
      const FavoritesView(),
      const SettingsView(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(_selectedIndex),
            child: screens[_selectedIndex],
          ),
        ),
      ),
      floatingActionButton: _selectedIndex == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: () => ScanFlow.start(context),
              icon: const Icon(Icons.document_scanner_rounded),
              label: Text(
                l10n.translate('scan'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _goTo,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.translate('home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.description_outlined),
              selectedIcon: const Icon(Icons.description_rounded),
              label: l10n.translate('recent'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border_rounded),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: l10n.translate('favorites'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.translate('settings'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared page header
// ---------------------------------------------------------------------------

class _PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _PageHeader({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: text.headlineSmall),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(subtitle!, style: text.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(searchQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final query = ref.watch(searchQueryProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: l10n.translate('search_hint'),
          prefixIcon: const Icon(Icons.search_rounded),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _controller.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                    FocusScope.of(context).unfocus();
                  },
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard (home tab)
// ---------------------------------------------------------------------------

class DashboardView extends ConsumerWidget {
  final VoidCallback onSeeAllRecent;
  const DashboardView({super.key, required this.onSeeAllRecent});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final query = ref.watch(searchQueryProvider);
    final foldersAsync = ref.watch(foldersStreamProvider);
    final docsAsync = ref.watch(documentsStreamProvider);
    final recent = ref.watch(recentDocumentsProvider);
    final docs = docsAsync.value ?? const <Document>[];
    final folders = foldersAsync.value ?? const <Folder>[];

    final header = SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 42,
                    height: 42,
                    cacheWidth: 126,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.translate('app_title'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${l10n.docCount(docs.length)} · ${folders.length} ${l10n.translate('folders').toLowerCase()}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _SearchField(),
        ],
      ),
    );

    if (docsAsync.hasError || foldersAsync.hasError) {
      return CustomScrollView(
        slivers: [
          header,
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.error_outline_rounded,
              title: l10n.translate(
                docsAsync.hasError ? 'error_docs' : 'error_folders',
              ),
              subtitle: '${docsAsync.error ?? foldersAsync.error}',
            ),
          ),
        ],
      );
    }

    if (query.isNotEmpty) {
      final results = ref.watch(filteredDocumentsProvider).toList()
        ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
      return CustomScrollView(
        slivers: [
          header,
          if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: '${l10n.translate('no_results')} « $query »',
                subtitle: l10n.translate('no_results_sub'),
              ),
            )
          else
            _docSliverList(results),
        ],
      );
    }

    final folderItems = <_FolderItem>[
      _FolderItem(
        id: null,
        name: l10n.translate('all_scans'),
        count: docs.length,
        color: AppColors.primary,
        icon: Icons.all_inbox_rounded,
      ),
      ...folders.map(
        (f) => _FolderItem(
          id: f.id,
          folder: f,
          name: f.name,
          count: docs.where((d) => d.folderId == f.id).length,
          color: f.color,
          icon: Icons.folder_rounded,
        ),
      ),
    ];

    return CustomScrollView(
      slivers: [
        header,
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 20),
          sliver: SliverToBoxAdapter(child: ScanHeroCard()),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.translate('folders'),
            actionLabel: l10n.translate('new_folder'),
            actionIcon: Icons.add_rounded,
            onAction: () => showFolderEditor(context, ref),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 120,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => _FolderCard(item: folderItems[i]),
              childCount: folderItems.length,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.translate('recent'),
            actionLabel: recent.isEmpty ? null : l10n.translate('see_all'),
            onAction: onSeeAllRecent,
          ),
        ),
        if (docsAsync.isLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (recent.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 120),
              child: EmptyState(
                icon: Icons.description_outlined,
                title: l10n.translate('no_documents'),
                subtitle: l10n.translate('no_documents_sub'),
              ),
            ),
          )
        else
          _docSliverList(recent.take(5).toList()),
      ],
    );
  }
}

Widget _docSliverList(List<Document> docs) {
  return SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
    sliver: SliverList.separated(
      itemCount: docs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => DocumentTile(document: docs[i]),
    ),
  );
}

class _FolderItem {
  final String? id;
  final Folder? folder;
  final String name;
  final int count;
  final Color color;
  final IconData icon;
  const _FolderItem({
    required this.id,
    this.folder,
    required this.name,
    required this.count,
    required this.color,
    required this.icon,
  });
}

class _FolderCard extends ConsumerWidget {
  final _FolderItem item;
  const _FolderCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final text = Theme.of(context).textTheme;
    final folder = item.folder;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                DocumentsListScreen(folderId: item.id, title: item.name),
          ),
        ),
        onLongPress: folder == null
            ? null
            : () => showFolderEditor(context, ref, existing: folder),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(icon: item.icon, color: item.color, size: 42),
                  const Spacer(),
                  if (folder != null)
                    SizedBox(
                      height: 32,
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        onSelected: (value) {
                          if (value == 'rename') {
                            showFolderEditor(context, ref, existing: folder);
                          } else if (value == 'delete') {
                            _confirmDeleteFolder(context, ref, folder);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'rename',
                            child: Row(
                              children: [
                                const Icon(Icons.edit_outlined, size: 20),
                                const SizedBox(width: 12),
                                Text(l10n.translate('rename')),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: AppColors.danger,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  l10n.translate('delete'),
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text(
                  item.name,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Text(l10n.docCount(item.count), style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDeleteFolder(
  BuildContext context,
  WidgetRef ref,
  Folder folder,
) async {
  final l10n = ref.read(appLocalizationsProvider);
  final ok = await showConfirmDialog(
    context,
    title: l10n.translate('delete_folder_title'),
    message: '« ${folder.name} »\n${l10n.translate('delete_folder_msg')}',
    confirmLabel: l10n.translate('delete'),
    cancelLabel: l10n.translate('cancel'),
  );
  if (!ok) return;

  final docRepo = ref.read(documentRepositoryProvider);
  final docs = ref.read(documentsStreamProvider).value ?? const <Document>[];
  for (final doc in docs.where((d) => d.folderId == folder.id)) {
    await docRepo.updateDocument(doc.copyWith(folderId: 'root'));
  }
  await ref.read(folderRepositoryProvider).deleteFolder(folder.id);
}

/// Bottom sheet to create or rename a folder (with color choice).
/// Returns the saved folder id, or null if cancelled.
Future<String?> showFolderEditor(
  BuildContext context,
  WidgetRef ref, {
  Folder? existing,
}) {
  final l10n = ref.read(appLocalizationsProvider);
  final controller = TextEditingController(text: existing?.name ?? '');
  var color = existing?.color ?? AppColors.folderPalette.first;

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        Future<void> submit() async {
          final name = controller.text.trim();
          if (name.isEmpty) return;
          final folder = existing != null
              ? existing.copyWith(name: name, color: color)
              : Folder(
                  id: const Uuid().v4(),
                  name: name,
                  color: color,
                  createdAt: DateTime.now(),
                );
          await ref.read(folderRepositoryProvider).saveFolder(folder);
          if (ctx.mounted) Navigator.pop(ctx, folder.id);
        }

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.translate(existing == null ? 'new_folder' : 'rename'),
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      hintText: l10n.translate('folder_name'),
                      prefixIcon: Icon(Icons.folder_rounded, color: color),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.translate('folder_color'),
                    style: Theme.of(ctx).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: AppColors.folderPalette.map((c) {
                      final selected = c.toARGB32() == color.toARGB32();
                      return GestureDetector(
                        onTap: () => setSheetState(() => color = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? Theme.of(ctx).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: selected
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(l10n.translate('cancel')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: submit,
                          child: Text(
                            l10n.translate(
                              existing == null ? 'create' : 'save',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

// ---------------------------------------------------------------------------
// Recent & favorites tabs
// ---------------------------------------------------------------------------

class RecentDocumentsView extends ConsumerWidget {
  const RecentDocumentsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final docs = ref.watch(recentDocumentsProvider);

    return Column(
      children: [
        _PageHeader(
          title: l10n.translate('recent'),
          subtitle: l10n.docCount(docs.length),
        ),
        Expanded(
          child: docs.isEmpty
              ? EmptyState(
                  icon: Icons.history_rounded,
                  title: l10n.translate('no_recent_docs'),
                  subtitle: l10n.translate('no_recent_sub'),
                )
              : DocumentListView(documents: docs),
        ),
      ],
    );
  }
}

class FavoritesView extends ConsumerWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final favorites = ref
        .watch(recentDocumentsProvider)
        .where((d) => d.isFavorite)
        .toList();

    return Column(
      children: [
        _PageHeader(
          title: l10n.translate('favorites'),
          subtitle: l10n.docCount(favorites.length),
        ),
        Expanded(
          child: favorites.isEmpty
              ? EmptyState(
                  icon: Icons.favorite_border_rounded,
                  title: l10n.translate('no_favorites'),
                  subtitle: l10n.translate('no_favorites_sub'),
                )
              : DocumentListView(documents: favorites),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Settings tab
// ---------------------------------------------------------------------------

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(languageProvider);
    final l10n = ref.watch(appLocalizationsProvider);
    final text = Theme.of(context).textTheme;

    Widget group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: text.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const Divider(indent: 70),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _PageHeader(title: l10n.translate('settings')),
        group(l10n.translate('appearance'), [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(
                      icon: Icons.palette_outlined,
                      color: Color(0xFF8B5CF6),
                      size: 40,
                    ),
                    const SizedBox(width: 14),
                    Text(l10n.translate('theme'), style: text.titleSmall),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.brightness_auto_outlined),
                        label: Text(l10n.translate('theme_system')),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_outlined),
                        label: Text(l10n.translate('theme_light')),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_outlined),
                        label: Text(l10n.translate('theme_dark')),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (s) => ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(s.first),
                  ),
                ),
              ],
            ),
          ),
        ]),
        group(l10n.translate('general'), [
          ListTile(
            leading: const IconBadge(
              icon: Icons.translate_rounded,
              color: AppColors.primary,
              size: 40,
            ),
            title: Text(l10n.translate('language')),
            subtitle: Text(language == 'fr' ? 'Français' : 'English'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _showLanguageSheet(context, ref, language, l10n),
          ),
        ]),
        group(l10n.translate('about'), [
          ListTile(
            leading: const IconBadge(
              icon: Icons.info_outline_rounded,
              color: AppColors.success,
              size: 40,
            ),
            title: Text(l10n.translate('app_title')),
            subtitle: Text('${l10n.translate('version')} 1.0.0'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: l10n.translate('app_title'),
              applicationVersion: '1.0.0',
              applicationIcon: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 52,
                  height: 52,
                ),
              ),
              children: [
                Text(l10n.translate('about_desc')),
                const SizedBox(height: 12),
                Text(
                  l10n.translate('developed_by'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ]),
        Center(
          child: Text(l10n.translate('developed_by'), style: text.bodySmall),
        ),
      ],
    );
  }

  void _showLanguageSheet(
    BuildContext context,
    WidgetRef ref,
    String current,
    AppLocalizations l10n,
  ) {
    final primary = Theme.of(context).colorScheme.primary;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(l10n.translate('choose_language')),
            for (final entry in const {
              'fr': ('Français', '🇫🇷'),
              'en': ('English', '🇬🇧'),
            }.entries)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                  leading: Text(
                    entry.value.$2,
                    style: const TextStyle(fontSize: 26),
                  ),
                  title: Text(
                    entry.value.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: current == entry.key
                      ? Icon(Icons.check_circle_rounded, color: primary)
                      : null,
                  onTap: () {
                    ref.read(languageProvider.notifier).setLanguage(entry.key);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
