import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    super.key,
    required this.store,
    required this.gameId,
    required this.onGoToOrders,
    required this.onGoToStore,
  });

  final AppStore store;
  final String gameId;
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToStore;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _playerIdController = TextEditingController();
  String? _selectedPackageId;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    final game = widget.store.gameById(widget.gameId);
    if (game != null && game.packages.isNotEmpty) {
      _selectedPackageId = game.packages.first.id;
    }
  }

  @override
  void dispose() {
    _playerIdController.dispose();
    super.dispose();
  }

  GamePackage? _packageFor(Game game) {
    for (final item in game.packages) {
      if (item.id == _selectedPackageId) return item;
    }
    return null;
  }

  String? _validatePlayerId(String? value) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) return 'أدخل معرّف اللاعب';
    if (!RegExp(r'^[0-9]{6,12}$').hasMatch(digits)) {
      return 'المعرّف يجب أن يتكون من 6 إلى 12 رقماً';
    }
    return null;
  }

  void _continue(Game game, GamePackage? gamePackage) {
    if (gamePackage == null) return;
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      if (!_showErrors) {
        setState(() => _showErrors = true);
      }
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          store: widget.store,
          game: game,
          gamePackage: gamePackage,
          playerId: _playerIdController.text.trim(),
          onGoToOrders: widget.onGoToOrders,
          onGoToStore: widget.onGoToStore,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final game = widget.store.gameById(widget.gameId);
        if (game == null || !game.isActive) {
          return Scaffold(
            appBar: AppBar(title: Text(game?.name ?? 'تفاصيل اللعبة')),
            body: EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'اللعبة غير متاحة حالياً',
              message:
                  'هذه اللعبة غير متاحة للشحن الآن. اختر لعبة أخرى من المتجر.',
              action: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('العودة للمتجر'),
              ),
            ),
          );
        }

        final selected = _packageFor(game);
        return Scaffold(
          appBar: AppBar(title: Text(game.name)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        EmojiAvatar(emoji: game.emoji, size: 72),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                game.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                game.tagline,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (game.description.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 12),
                      Text(
                        game.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              InfoBanner(
                icon: Icons.verified_user_outlined,
                text:
                    'يتم الشحن مباشرة إلى معرّف اللاعب خلال دقائق من تأكيد الدفع.',
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
              ),
              const SizedBox(height: 22),
              const SectionHeader(title: 'اختر الباقة'),
              const SizedBox(height: 8),
              for (final item in game.packages)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PackageTile(
                    gamePackage: item,
                    currencyName: game.currencyName,
                    selected: item.id == _selectedPackageId,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedPackageId = item.id);
                    },
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                'معرّف اللاعب',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Form(
                key: _formKey,
                autovalidateMode: _showErrors
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                child: TextFormField(
                  controller: _playerIdController,
                  validator: _validatePlayerId,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'معرّف اللاعب',
                    hintText: 'مثال: 2489173654',
                    helperText: 'تجد المعرّف في ملف اللاعب داخل اللعبة.',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'تأكد من صحة المعرّف قبل الدفع، فلا يمكن استرجاع الشحن بعد تنفيذه.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الإجمالي',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selected == null
                                ? 'اختر باقة'
                                : formatSdg(selected.price),
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed:
                      selected == null ? null : () => _continue(game, selected),
                  icon: const Icon(Icons.lock_rounded),
                  label: const Text('متابعة الدفع'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.gamePackage,
    required this.currencyName,
    required this.selected,
    required this.onTap,
  });

  final GamePackage gamePackage;
  final String currencyName;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selectedForeground = scheme.onPrimaryContainer;
    final emoji = currencyName.contains('جوهرة') ? '💎' : '🪙';
    return AppCard(
      padding: const EdgeInsets.all(12),
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderColor: selected ? scheme.primary : null,
      borderWidth: selected ? 2 : 1,
      onTap: onTap,
      child: Row(
        children: [
          EmojiAvatar(
            emoji: emoji,
            size: 44,
            background:
                selected ? scheme.surface : scheme.surfaceContainerHighest,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gamePackage.displayLabel(currencyName),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: selected ? selectedForeground : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatSdg(gamePackage.price),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: selected ? selectedForeground : scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? selectedForeground : scheme.outline,
          ),
        ],
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.store,
    required this.game,
    required this.gamePackage,
    required this.playerId,
    required this.onGoToOrders,
    required this.onGoToStore,
  });

  final AppStore store;
  final Game game;
  final GamePackage gamePackage;
  final String playerId;
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToStore;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _accountController = TextEditingController();
  late final AnimationController _progressController;
  PaymentMethod _method = PaymentMethod.okash;
  bool _submitting = false;
  bool _completed = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..addStatusListener(_handleProgressStatus);
  }

  @override
  void dispose() {
    _progressController
      ..removeStatusListener(_handleProgressStatus)
      ..dispose();
    _accountController.dispose();
    super.dispose();
  }

  void _handleProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _finishOrder();
    }
  }

  String? _validateAccount(String? value) {
    final digits = value?.trim() ?? '';
    if (digits.isEmpty) return 'أدخل ${_method.accountLabel}';
    if (digits.length < 9 || digits.length > 16) {
      return 'أدخل رقماً صحيحاً من 9 إلى 16 خانة';
    }
    return null;
  }

  void _submit() {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      if (!_showErrors) {
        setState(() => _showErrors = true);
      }
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _submitting = true);
    _progressController.forward(from: 0);
  }

  void _finishOrder() {
    if (!mounted || _completed) return;
    _completed = true;
    final order = widget.store.placeOrder(
      game: widget.game,
      gamePackage: widget.gamePackage,
      playerId: widget.playerId,
      paymentMethod: _method,
      paymentAccount: _accountController.text.trim(),
    );
    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderSuccessScreen(
          store: widget.store,
          orderId: order.id,
          onGoToOrders: widget.onGoToOrders,
          onGoToStore: widget.onGoToStore,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = widget.game;
    final gamePackage = widget.gamePackage;
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('إتمام الدفع')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                              gamePackage.displayLabel(game.currencyName),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatSdg(gamePackage.price),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  DetailRow(label: 'معرّف اللاعب', value: widget.playerId),
                  const DetailRow(label: 'التسليم', value: 'رقمي وفوري'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'طريقة الدفع'),
            const SizedBox(height: 8),
            for (final method in PaymentMethod.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PaymentMethodTile(
                  method: method,
                  selected: _method == method,
                  onTap: _submitting
                      ? null
                      : () {
                          if (_method == method) return;
                          HapticFeedback.selectionClick();
                          setState(() => _method = method);
                        },
                ),
              ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              autovalidateMode: _showErrors
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: TextFormField(
                controller: _accountController,
                enabled: !_submitting,
                validator: _validateAccount,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                ],
                decoration: InputDecoration(
                  labelText: _method.accountLabel,
                  hintText: _method.accountHint,
                  helperText: 'أدخل الرقم المرتبط بمحفظتك أو حسابك.',
                  prefixIcon: const Icon(Icons.dialpad_rounded),
                ),
              ),
            ),
            const SizedBox(height: 18),
            InfoBanner(
              icon: Icons.info_outline_rounded,
              text:
                  'هذه نسخة تجريبية: تتم محاكاة الدفع داخل التطبيق دون خصم أموال حقيقية.',
              backgroundColor: scheme.surfaceContainerHighest,
              foregroundColor: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 18),
            AppCard(
              child: Column(
                children: [
                  DetailRow(
                    label: 'سعر الباقة',
                    value: formatSdg(gamePackage.price),
                  ),
                  const DetailRow(label: 'رسوم الخدمة', value: 'مجاناً'),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'الإجمالي',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatSdg(gamePackage.price),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: BottomActionBar(
          child: _submitting
              ? _CheckoutProgress(controller: _progressController)
              : FilledButton.icon(
                  key: const Key('confirm-payment'),
                  onPressed: _submit,
                  icon: const Icon(Icons.lock_rounded),
                  label: const Text('تأكيد الدفع'),
                ),
        ),
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return AppCard(
      padding: const EdgeInsets.all(12),
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderColor: selected ? scheme.primary : null,
      borderWidth: selected ? 2 : 1,
      onTap: onTap,
      child: Row(
        children: [
          EmojiAvatar(
            emoji: method.emoji,
            size: 44,
            background:
                selected ? scheme.surface : scheme.surfaceContainerHighest,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  method.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  method.hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: selected ? scheme.onPrimaryContainer : scheme.outline,
          ),
        ],
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  const _CheckoutProgress({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.sync_rounded, size: 20, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'جارٍ تأكيد الدفع...',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final percent = (controller.value * 100).round();
            return Semantics(
              label: 'تقدم الدفع',
              value: '$percent%',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  key: const Key('checkout-progress'),
                  value: controller.value,
                  minHeight: 8,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({
    super.key,
    required this.store,
    required this.orderId,
    required this.onGoToOrders,
    required this.onGoToStore,
  });

  final AppStore store;
  final String orderId;
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToStore;

  void _leaveTo(BuildContext context, VoidCallback switchTab) {
    switchTab();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopScope(
      canPop: false,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final order = store.orderById(orderId);
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text('تم الطلب'),
            ),
            body: order == null
                ? EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'الطلب غير موجود',
                    message: 'قد تكون البيانات التجريبية أُعيد تعيينها.',
                    action: FilledButton.icon(
                      onPressed: () => _leaveTo(context, onGoToStore),
                      icon: const Icon(Icons.storefront_rounded),
                      label: const Text('العودة للمتجر'),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    children: [
                      Center(
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            color: statusVisual(
                              context,
                              OrderStatus.completed,
                            ).background,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 52,
                            color: statusVisual(
                              context,
                              OrderStatus.completed,
                            ).foreground,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'تم تأكيد طلبك بنجاح',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'رقم الطلب ${order.id}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'سنقوم بشحن حسابك خلال دقائق. يمكنك متابعة الحالة من صفحة طلباتي.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                EmojiAvatar(
                                  emoji: order.gameEmoji,
                                  size: 52,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        order.gameName,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        order.packageLabel,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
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
                            const SizedBox(height: 8),
                            StatusDetailRow(status: order.status),
                            DetailRow(
                              label: 'معرّف اللاعب',
                              value: order.playerId,
                            ),
                            DetailRow(
                              label: 'طريقة الدفع',
                              value: order.paymentMethod.label,
                            ),
                            DetailRow(
                              label: 'المبلغ المدفوع',
                              value: formatSdg(order.amount),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => _leaveTo(context, onGoToOrders),
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: const Text('تتبع الطلب'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _leaveTo(context, onGoToStore),
                        icon: const Icon(Icons.storefront_rounded),
                        label: const Text('العودة للمتجر'),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
