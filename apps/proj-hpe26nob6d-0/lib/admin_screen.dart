import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_editor_screen.dart';
import 'models.dart';
import 'store.dart';
import 'widgets.dart';

enum _AdminSection { orders, games }

enum _StatTone { primary, tertiary, success, neutral }

class AdminScreen extends StatefulWidget {
  const AdminScreen({
    super.key,
    required this.store,
    required this.onOpenOrder,
  });

  final AppStore store;
  final ValueChanged<String> onOpenOrder;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  _AdminSection _section = _AdminSection.orders;
  OrderStatus? _statusFilter;

  void _setStatusFilter(OrderStatus? status) {
    HapticFeedback.selectionClick();
    setState(() => _statusFilter = status);
  }

  void _openEditor(BuildContext context, {String? gameId}) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameEditorScreen(
          store: widget.store,
          gameId: gameId,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteGame(Game game) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('حذف اللعبة؟'),
          content: Text(
            'سيتم حذف "${game.name}" من المتجر. ستبقى الطلبات السابقة محفوظة في السجل.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    HapticFeedback.mediumImpact();
    widget.store.deleteGame(game.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم حذف ${game.name} من المتجر.')),
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('استعادة البيانات التجريبية؟'),
          content: const Text(
            'سيتم استبدال جميع الطلبات والألعاب الحالية بالبيانات التجريبية الأصلية. لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('استعادة'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    HapticFeedback.mediumImpact();
    widget.store.resetDemoData();
    if (_statusFilter != null) {
      setState(() => _statusFilter = null);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت استعادة البيانات التجريبية.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'خيارات لوحة التحكم',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'reset') {
                _confirmReset();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded),
                    SizedBox(width: 10),
                    Flexible(child: Text('استعادة البيانات التجريبية')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final orders = widget.store.orders;
          final games = widget.store.games;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'نظرة عامة على المتجر',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _StatCard(
                          icon: Icons.payments_rounded,
                          label: 'إجمالي المبيعات',
                          value: formatSdg(widget.store.completedRevenue),
                          tone: _StatTone.success,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _StatCard(
                          icon: Icons.autorenew_rounded,
                          label: 'طلبات قيد التنفيذ',
                          value: '${widget.store.activeOrdersCount}',
                          tone: _StatTone.primary,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _StatCard(
                          icon: Icons.receipt_long_rounded,
                          label: 'إجمالي الطلبات',
                          value: '${orders.length}',
                          tone: _StatTone.neutral,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _StatCard(
                          icon: Icons.sports_esports_rounded,
                          label: 'الألعاب النشطة',
                          value: '${widget.store.activeGamesCount}',
                          tone: _StatTone.tertiary,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_AdminSection>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<_AdminSection>(
                      value: _AdminSection.orders,
                      icon: Icon(Icons.receipt_long_rounded),
                      label: Text('الطلبات'),
                    ),
                    ButtonSegment<_AdminSection>(
                      value: _AdminSection.games,
                      icon: Icon(Icons.sports_esports_rounded),
                      label: Text('الألعاب'),
                    ),
                  ],
                  selected: {_section},
                  onSelectionChanged: (selection) {
                    HapticFeedback.selectionClick();
                    setState(() => _section = selection.first);
                  },
                ),
              ),
              const SizedBox(height: 20),
              if (_section == _AdminSection.orders)
                ..._buildOrdersSection(context, orders)
              else
                ..._buildGamesSection(context, games),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildOrdersSection(BuildContext context, List<Order> orders) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filtered = _statusFilter == null
        ? orders
        : orders.where((order) => order.status == _statusFilter).toList();

    return [
      const SectionHeader(title: 'إدارة الطلبات'),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: _statusFilter == null,
              onSelected: (_) => _setStatusFilter(null),
            ),
            for (final status in OrderStatus.values)
              ChoiceChip(
                label: Text(status.label),
                selected: _statusFilter == status,
                onSelected: (_) => _setStatusFilter(status),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (orders.isEmpty)
        AppCard(
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'لا توجد طلبات بعد',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ستظهر طلبات العملاء هنا فور إنشائها من المتجر.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        )
      else if (filtered.isEmpty)
        AppCard(
          child: Column(
            children: [
              Icon(
                Icons.filter_alt_off_outlined,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'لا توجد طلبات بهذه الحالة',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'جرّب حالة أخرى أو اعرض جميع الطلبات.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => _setStatusFilter(null),
                icon: const Icon(Icons.list_alt_rounded),
                label: const Text('عرض كل الطلبات'),
              ),
            ],
          ),
        )
      else
        for (final order in filtered)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _AdminOrderCard(
              order: order,
              onTap: () {
                HapticFeedback.selectionClick();
                widget.onOpenOrder(order.id);
              },
            ),
          ),
    ];
  }

  List<Widget> _buildGamesSection(BuildContext context, List<Game> games) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return [
      const SectionHeader(title: 'إدارة الألعاب'),
      const SizedBox(height: 8),
      if (games.isEmpty)
        AppCard(
          child: Column(
            children: [
              Icon(
                Icons.sports_esports_outlined,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'لا توجد ألعاب في المتجر',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'أضف أول لعبة وحدد باقاتها وأسعارها لتظهر للعملاء.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('إضافة أول لعبة'),
                ),
              ),
            ],
          ),
        )
      else ...[
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _openEditor(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة لعبة'),
          ),
        ),
        const SizedBox(height: 12),
        for (final game in games)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _AdminGameCard(
              game: game,
              onToggle: (value) {
                HapticFeedback.selectionClick();
                widget.store.setGameActive(game.id, value);
              },
              onEdit: () => _openEditor(context, gameId: game.id),
              onDelete: () => _confirmDeleteGame(game),
            ),
          ),
      ],
    ];
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final String value;
  final _StatTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Color background;
    final Color foreground;
    switch (tone) {
      case _StatTone.primary:
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
      case _StatTone.tertiary:
        background = scheme.tertiaryContainer;
        foreground = scheme.onTertiaryContainer;
      case _StatTone.success:
        final visual = statusVisual(context, OrderStatus.completed);
        background = visual.background;
        foreground = visual.foreground;
      case _StatTone.neutral:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
    }
    return AppCard(
      padding: const EdgeInsets.all(14),
      color: background,
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  const _AdminOrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiAvatar(emoji: order.gameEmoji, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.gameName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.packageLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'معرّف اللاعب: ${order.playerId}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 10),
          Text(
            'رقم الطلب ${order.id}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                formatSdg(order.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: scheme.primary,
                ),
              ),
              StatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                formatDateTime(order.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'تحديث الحالة',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.tune_rounded, size: 18, color: scheme.primary),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminGameCard extends StatelessWidget {
  const _AdminGameCard({
    required this.game,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Game game;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColor =
        game.isActive ? scheme.primary : scheme.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmojiAvatar(emoji: game.emoji, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      game.tagline.isEmpty ? 'شحن مباشر وآمن' : game.tagline,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${game.packages.length} باقات • تبدأ من ${formatSdg(game.startingPrice)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: game.isActive,
                onChanged: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    game.isActive
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    size: 18,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      game.isActive ? 'ظاهرة للعملاء' : 'مخفية عن العملاء',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('تعديل'),
                  ),
                  TextButton.icon(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: scheme.error,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('حذف'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
