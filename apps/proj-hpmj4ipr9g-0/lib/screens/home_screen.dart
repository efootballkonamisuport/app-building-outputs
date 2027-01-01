import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../screens/note_editor_sheet.dart';
import '../state/note_store.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_text.dart';
import '../widgets/app_category_chip.dart';
import '../widgets/delete_note_dialog.dart';
import '../widgets/note_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onToggleTheme,
  });

  final NoteStore store;
  final VoidCallback onToggleTheme;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.store.setQuery('');
    _searchFocus.unfocus();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteWithUndo(Note note) {
    final removed = widget.store.delete(note.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('تم حذف «${_shortTitle(removed.title)}»'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () => widget.store.upsert(removed),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(Note note) {
    return showDeleteNoteDialog(context, note);
  }

  Future<void> _openEditor([Note? existingNote]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();

    final result = await showModalBottomSheet<EditorResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.48),
      builder: (sheetContext) {
        return NoteEditorSheet(
          key: ValueKey<String>(existingNote?.id ?? 'new-note'),
          categories: kCategories,
          initialNote: existingNote,
          initialCategoryId: widget.store.selectedCategoryId,
        );
      },
    );

    if (!mounted || result == null) return;

    switch (result) {
      case EditorSaved(:final Note note):
        final isNew = existingNote == null;
        widget.store.upsert(note);
        if (isNew && widget.store.isFiltering) {
          final isVisible =
              widget.store.visibleNotes.any((item) => item.id == note.id);
          if (!isVisible) {
            _searchController.clear();
            widget.store.clearFilters();
          }
        }
        _showMessage(isNew ? 'تم حفظ الملاحظة' : 'تم تحديث الملاحظة');
      case EditorDeleted(:final Note note):
        _deleteWithUndo(note);
    }
  }

  String _shortTitle(String title) {
    if (title.length <= 28) return title;
    return '${title.substring(0, 28)}…';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final store = widget.store;
        final notes = store.visibleNotes;
        final hasAnyNote = store.totalCount > 0;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: _Header(
                      isDark: theme.brightness == Brightness.dark,
                      onToggleTheme: widget.onToggleTheme,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildSearchField(context)),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Text(
                      'التصنيفات',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _buildCategoryFilter(context)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child:
                        _ListHeader(store: store, visibleCount: notes.length),
                  ),
                ),
                if (notes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 132),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final note = notes[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: ValueKey<String>('note-${note.id}'),
                              direction: DismissDirection.endToStart,
                              dismissThresholds: const <DismissDirection,
                                  double>{
                                DismissDirection.endToStart: 0.35,
                              },
                              confirmDismiss: (_) => _confirmDelete(note),
                              onDismissed: (_) => _deleteWithUndo(note),
                              background:
                                  _SwipeDeleteBackground(scheme: scheme),
                              child: NoteCard(
                                note: note,
                                category: categoryById(note.categoryId),
                                index: index,
                                onTap: () => _openEditor(note),
                                onTogglePinned: () {
                                  widget.store.togglePinned(note.id);
                                },
                              ),
                            ),
                          );
                        },
                        childCount: notes.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: hasAnyNote
              ? FloatingActionButton.extended(
                  onPressed: () => _openEditor(),
                  tooltip: 'إضافة ملاحظة جديدة',
                  icon: const Icon(Icons.add_rounded, size: 24),
                  label: const Text('ملاحظة جديدة'),
                )
              : null,
        );
      },
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final store = widget.store;

    return TextField(
      controller: _searchController,
      focusNode: _searchFocus,
      onChanged: store.setQuery,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _searchFocus.unfocus(),
      onTapOutside: (_) => _searchFocus.unfocus(),
      style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: 'ابحث في ملاحظاتك',
        fillColor: scheme.surface,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: store.query.isNotEmpty
            ? IconButton(
                onPressed: _clearSearch,
                tooltip: 'مسح البحث',
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    final theme = Theme.of(context);
    final store = widget.store;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: <Widget>[
          AppCategoryChip(
            label: 'الكل',
            icon: Icons.grid_view_rounded,
            selected: store.selectedCategoryId == null,
            count: store.totalCount,
            onTap: () => store.setCategory(null),
          ),
          const SizedBox(width: 8),
          for (final category in kCategories) ...<Widget>[
            AppCategoryChip(
              label: category.label,
              icon: category.icon,
              iconColor: category.colorFor(theme.brightness),
              selected: store.selectedCategoryId == category.id,
              count: store.countForCategory(category.id),
              onTap: () => store.setCategory(category.id),
            ),
            const SizedBox(width: 8),
          ],
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final store = widget.store;

    if (store.totalCount == 0) {
      return _EmptyState(
        icon: Icons.edit_note_rounded,
        title: 'ابدأ مفكرتك الأولى',
        description:
            'دوّن خلاصاتك وأفكارك، وثبّت ما يحتاج مراجعة قبل الاختبار.',
        actionLabel: 'أضف أول ملاحظة',
        actionIcon: Icons.add_rounded,
        onAction: () => _openEditor(),
        primaryAction: true,
      );
    }

    if (store.query.trim().isNotEmpty) {
      return _EmptyState(
        icon: Icons.search_off_rounded,
        title: 'لا نتائج مطابقة',
        description: 'جرّب كلمة أقصر أو امسح البحث لعرض كل ملاحظاتك.',
        actionLabel: 'مسح البحث',
        actionIcon: Icons.close_rounded,
        onAction: _clearSearch,
        primaryAction: false,
      );
    }

    return _EmptyState(
      icon: Icons.folder_open_rounded,
      title: 'لا ملاحظات في هذا التصنيف',
      description: 'جرّب تصنيفًا آخر أو أضف ملاحظة جديدة هنا.',
      actionLabel: 'عرض كل الملاحظات',
      actionIcon: Icons.grid_view_rounded,
      onAction: () => store.setCategory(null),
      primaryAction: false,
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isDark, required this.onToggleTheme});

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        const ExcludeSemantics(child: _LogoMark()),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('مفكرة مراجعات', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 2),
              Text(
                formatFullDate(DateTime.now()),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _ThemeToggle(isDark: isDark, onToggle: onToggleTheme),
      ],
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final gradientEnd = Color.lerp(scheme.primary, scheme.secondary, 0.38)!;

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[scheme.primary, gradientEnd],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.primary.withValues(alpha: isDark ? 0.30 : 0.24),
            blurRadius: 14,
            offset: const Offset(0, 5),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Center(
            child: Icon(
              Icons.auto_stories_rounded,
              color: scheme.onPrimary,
              size: 26,
            ),
          ),
          PositionedDirectional(
            top: 7,
            start: 7,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: scheme.secondary,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle({required this.isDark, required this.onToggle});

  final bool isDark;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = isDark ? 'فاتح' : 'داكن';
    final tooltip =
        isDark ? 'التبديل إلى الوضع الفاتح' : 'التبديل إلى الوضع الداكن';

    void handleToggle() {
      HapticFeedback.selectionClick();
      onToggle();
    }

    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        onTap: handleToggle,
        child: Material(
          color: scheme.surface,
          shape: StadiumBorder(
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: handleToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.store, required this.visibleCount});

  final NoteStore store;
  final int visibleCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isSearching = store.query.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          isSearching ? 'نتائج البحث' : 'ملاحظاتك',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 2),
        Text(
          _subtitle(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _subtitle() {
    if (store.totalCount == 0) return 'لا توجد ملاحظات بعد';
    if (store.isFiltering) {
      if (visibleCount == 0) return 'لا نتائج ضمن هذا التصنيف';
      return '${notesCountLabel(visibleCount)} معروضة';
    }
    if (store.pinnedCount > 0) {
      return '${notesCountLabel(store.totalCount)}، المثبتة أولًا للمراجعة';
    }
    return notesCountLabel(store.totalCount);
  }
}

class _SwipeDeleteBackground extends StatelessWidget {
  const _SwipeDeleteBackground({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.delete_outline_rounded,
            color: scheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Text(
            'حذف',
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    required this.primaryAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;
  final bool primaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 112),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: SizedBox(
                width: double.infinity,
                child: primaryAction
                    ? FilledButton.icon(
                        onPressed: onAction,
                        icon: Icon(actionIcon),
                        label: Text(actionLabel),
                      )
                    : OutlinedButton.icon(
                        onPressed: onAction,
                        icon: Icon(actionIcon),
                        label: Text(actionLabel),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(64, 56),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
