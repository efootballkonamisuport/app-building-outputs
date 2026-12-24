import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onBrowseGames,
    required this.onOpenGame,
    required this.onOpenAdmin,
  });

  final AppStore store;
  final VoidCallback onBrowseGames;
  final ValueChanged<String> onOpenGame;
  final VoidCallback onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('GameTopUp السودان')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final games = store.activeGames;
          final hasGames = games.isNotEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _HeroCard(
                hasGames: hasGames,
                onAction: hasGames ? onBrowseGames : onOpenAdmin,
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'الألعاب المتاحة',
                actionLabel: hasGames ? 'عرض الكل' : null,
                onAction: onBrowseGames,
              ),
              const SizedBox(height: 8),
              if (hasGames)
                ...games.map(
                  (game) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GameCard(
                      game: game,
                      onTap: () => onOpenGame(game.id),
                    ),
                  ),
                )
              else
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
                        'لا توجد ألعاب متاحة حالياً',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'يمكنك إضافة لعبة جديدة من لوحة التحكم.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              const SectionHeader(title: 'لماذا GameTopUp؟'),
              const SizedBox(height: 8),
              const _FeaturesCard(),
              const SizedBox(height: 24),
              const SectionHeader(title: 'طرق الدفع'),
              const SizedBox(height: 8),
              const _PaymentMethodsCard(),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'جميع الأسعار بالجنيه السوداني',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.hasGames, required this.onAction});

  final bool hasGames;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              scheme.primaryContainer,
              Color.lerp(
                      scheme.primaryContainer, scheme.tertiaryContainer, 0.6) ??
                  scheme.tertiaryContainer,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -54,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -64,
              right: -32,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bolt_rounded, size: 20, color: foreground),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'شحن فوري وآمن',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'اشحن فري فاير وببجي\nفي ثوانٍ',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'جواهر فري فاير وشدات ببجي موبايل بأسعار واضحة وطرق دفع سودانية محلية.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: PaymentMethod.values
                        .map((method) => _HeroPayChip(method: method))
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        onAction();
                      },
                      icon: Icon(
                        hasGames
                            ? Icons.sports_esports_rounded
                            : Icons.tune_rounded,
                      ),
                      label: Text(hasGames ? 'اشحن الآن' : 'إدارة الألعاب'),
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

class _HeroPayChip extends StatelessWidget {
  const _HeroPayChip({required this.method});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            method.emoji,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 14, height: 1),
          ),
          const SizedBox(width: 6),
          Text(
            method.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturesCard extends StatelessWidget {
  const _FeaturesCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          _FeatureRow(
            icon: Icons.bolt_rounded,
            title: 'شحن سريع',
            description: 'تنفيذ الطلب مباشرة بعد تأكيد الدفع.',
          ),
          Divider(),
          _FeatureRow(
            icon: Icons.account_balance_wallet_rounded,
            title: 'دفع محلي',
            description: 'أوكاش، ماي كاش، وبنكك في مكان واحد.',
          ),
          Divider(),
          _FeatureRow(
            icon: Icons.receipt_long_rounded,
            title: 'تتبع واضح',
            description: 'تابع حالة كل طلب خطوة بخطوة.',
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: scheme.onSecondaryContainer, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodsCard extends StatelessWidget {
  const _PaymentMethodsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < PaymentMethod.values.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  EmojiAvatar(
                    emoji: PaymentMethod.values[i].emoji,
                    size: 44,
                    background: scheme.surfaceContainerHighest,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          PaymentMethod.values[i].label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          PaymentMethod.values[i].hint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Row(
        children: [
          EmojiAvatar(emoji: game.emoji, size: 60),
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
                  game.tagline,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'تبدأ من ${formatSdg(game.startingPrice)}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 20,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class GamesScreen extends StatefulWidget {
  const GamesScreen({
    super.key,
    required this.store,
    required this.onOpenGame,
    required this.onOpenAdmin,
  });

  final AppStore store;
  final ValueChanged<String> onOpenGame;
  final VoidCallback onOpenAdmin;

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الألعاب')),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final allGames = widget.store.activeGames;
          final normalizedQuery = _query.trim().toLowerCase();
          final results = normalizedQuery.isEmpty
              ? allGames
              : allGames.where((game) {
                  return game.name.toLowerCase().contains(normalizedQuery) ||
                      game.tagline.toLowerCase().contains(normalizedQuery) ||
                      game.currencyName.toLowerCase().contains(normalizedQuery);
                }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن لعبة...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'مسح البحث',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: allGames.isEmpty
                    ? EmptyState(
                        icon: Icons.sports_esports_outlined,
                        title: 'لا توجد ألعاب متاحة حالياً',
                        message: 'أضف لعبة من لوحة التحكم لتظهر للعملاء هنا.',
                        action: FilledButton.icon(
                          onPressed: widget.onOpenAdmin,
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('فتح لوحة التحكم'),
                        ),
                      )
                    : results.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'لا توجد نتائج',
                            message:
                                'لم نعثر على لعبة تطابق "$_query". جرّب اسماً آخر.',
                            action: OutlinedButton.icon(
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.clear_all_rounded),
                              label: const Text('مسح البحث'),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                            itemCount: results.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final game = results[index];
                              return GameCard(
                                game: game,
                                onTap: () => widget.onOpenGame(game.id),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}
