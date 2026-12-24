import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'widgets.dart';

class _PackageDraft {
  _PackageDraft({
    this.id,
    String amount = '',
    String price = '',
    String bonus = '',
  })  : amountController = TextEditingController(text: amount),
        priceController = TextEditingController(text: price),
        bonusController = TextEditingController(text: bonus);

  final String? id;
  final TextEditingController amountController;
  final TextEditingController priceController;
  final TextEditingController bonusController;

  void dispose() {
    amountController.dispose();
    priceController.dispose();
    bonusController.dispose();
  }
}

class GameEditorScreen extends StatefulWidget {
  const GameEditorScreen({super.key, required this.store, this.gameId});

  final AppStore store;
  final String? gameId;

  @override
  State<GameEditorScreen> createState() => _GameEditorScreenState();
}

class _GameEditorScreenState extends State<GameEditorScreen> {
  static const List<String> _emojiOptions = [
    '🔥',
    '🎯',
    '🎮',
    '🕹️',
    '⚽',
    '🏎️',
    '🧙',
    '🛡️',
    '⚔️',
    '👑',
    '🚀',
    '🏆',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _taglineController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController();
  final List<_PackageDraft> _packages = [];

  Game? _existing;
  String _emoji = '🎮';
  bool _active = true;
  String? _packageError;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    final game =
        widget.gameId == null ? null : widget.store.gameById(widget.gameId!);
    _existing = game;
    if (game != null) {
      _nameController.text = game.name;
      _taglineController.text = game.tagline;
      _descriptionController.text = game.description;
      _currencyController.text = game.currencyName;
      _emoji = game.emoji;
      _active = game.isActive;
      for (final item in game.packages) {
        _packages.add(
          _PackageDraft(
            id: item.id,
            amount: '${item.amount}',
            price: '${item.price}',
            bonus: item.bonus > 0 ? '${item.bonus}' : '',
          ),
        );
      }
    } else {
      _emoji = '🎮';
      _active = true;
      _packages.addAll([
        _PackageDraft(amount: '100', price: '2500'),
        _PackageDraft(amount: '310', price: '7000'),
        _PackageDraft(amount: '520', price: '11500'),
      ]);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    _descriptionController.dispose();
    _currencyController.dispose();
    for (final draft in _packages) {
      draft.dispose();
    }
    super.dispose();
  }

  void _addPackage() {
    HapticFeedback.selectionClick();
    setState(() {
      _packageError = null;
      _packages.add(_PackageDraft());
    });
  }

  void _removePackage(int index) {
    if (_packages.length <= 1) return;
    HapticFeedback.selectionClick();
    setState(() {
      _packageError = null;
      _packages.removeAt(index).dispose();
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) {
      setState(() => _showErrors = true);
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
              content: Text('أكمل الحقول المطلوبة ثم أعد المحاولة.')),
        );
      return;
    }

    final now = DateTime.now().microsecondsSinceEpoch;
    final parsedPackages = <GamePackage>[];
    for (var i = 0; i < _packages.length; i++) {
      final draft = _packages[i];
      final amount = int.tryParse(draft.amountController.text.trim());
      final price = int.tryParse(draft.priceController.text.trim());
      final bonusText = draft.bonusController.text.trim();
      final bonus = bonusText.isEmpty ? 0 : int.tryParse(bonusText);
      if (amount == null ||
          amount <= 0 ||
          price == null ||
          price <= 0 ||
          bonus == null ||
          bonus < 0) {
        HapticFeedback.heavyImpact();
        setState(() {
          _packageError =
              'تأكد من إدخال كمية وسعر صحيحين لكل باقة، وأن البونص صفر أو أكثر.';
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
                content: Text('راجع بيانات الباقات ثم أعد المحاولة.')),
          );
        return;
      }
      parsedPackages.add(
        GamePackage(
          id: draft.id ?? 'pkg_${now}_$i',
          amount: amount,
          price: price,
          bonus: bonus,
        ),
      );
    }
    parsedPackages.sort((a, b) => a.amount.compareTo(b.amount));

    final name = _nameController.text.trim();
    final tagline = _taglineController.text.trim();
    final description = _descriptionController.text.trim();
    final currency = _currencyController.text.trim();
    final game = Game(
      id: _existing?.id ?? 'game_$now',
      name: name,
      emoji: _emoji,
      tagline: tagline.isEmpty ? 'شحن مباشر وآمن داخل اللعبة' : tagline,
      description: description.isEmpty
          ? 'اختر الباقة المناسبة وأدخل معرّف اللاعب ليتم شحن حسابك مباشرة.'
          : description,
      currencyName: currency,
      packages: parsedPackages,
      isActive: _active,
    );

    if (_existing == null) {
      widget.store.addGame(game);
    } else {
      widget.store.updateGame(game);
    }
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _existing == null
                ? 'تمت إضافة ${game.name} إلى المتجر.'
                : 'تم حفظ تعديلات ${game.name}.',
          ),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_existing == null ? 'إضافة لعبة' : 'تعديل اللعبة'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode:
            _showErrors ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const SectionHeader(title: 'بيانات اللعبة'),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'أدخل اسم اللعبة';
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                    inputFormatters: [LengthLimitingTextInputFormatter(30)],
                    decoration: const InputDecoration(
                      labelText: 'اسم اللعبة',
                      hintText: 'مثال: فري فاير',
                      prefixIcon: Icon(Icons.sports_esports_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _taglineController,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [LengthLimitingTextInputFormatter(70)],
                    decoration: const InputDecoration(
                      labelText: 'وصف قصير (اختياري)',
                      hintText: 'مثال: شحن جواهر بشكل فوري',
                      prefixIcon: Icon(Icons.short_text_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    inputFormatters: [LengthLimitingTextInputFormatter(220)],
                    decoration: const InputDecoration(
                      labelText: 'نبذة عن اللعبة (اختياري)',
                      hintText: 'اكتب وصفاً مختصراً يظهر في صفحة اللعبة.',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _currencyController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'أدخل اسم العملة داخل اللعبة';
                      }
                      return null;
                    },
                    textInputAction: TextInputAction.done,
                    inputFormatters: [LengthLimitingTextInputFormatter(20)],
                    decoration: const InputDecoration(
                      labelText: 'اسم العملة داخل اللعبة',
                      hintText: 'مثال: جوهرة أو شدة',
                      prefixIcon: Icon(Icons.toll_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'أيقونة اللعبة'),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اختر رمزاً يعبّر عن اللعبة',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final emoji in _emojiOptions)
                        ChoiceChip(
                          label: Text(
                            emoji,
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(fontSize: 22, height: 1.2),
                          ),
                          selected: _emoji == emoji,
                          showCheckmark: false,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _emoji = emoji);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                title: Text(
                  'متاحة للشحن الآن',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle:
                    const Text('عند الإيقاف تختفي اللعبة من متجر العملاء.'),
                value: _active,
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  setState(() => _active = value);
                },
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'الباقات والأسعار'),
            const SizedBox(height: 8),
            if (_packageError != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _packageError!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            for (var i = 0; i < _packages.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildPackageCard(context, i),
              ),
            OutlinedButton.icon(
              onPressed: _addPackage,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة باقة'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_rounded),
          label: Text(_existing == null ? 'إضافة اللعبة' : 'حفظ التغييرات'),
        ),
      ),
    );
  }

  Widget _buildPackageCard(BuildContext context, int index) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final draft = _packages[index];
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'الباقة ${index + 1}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'حذف الباقة',
                onPressed:
                    _packages.length > 1 ? () => _removePackage(index) : null,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: draft.amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(7),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'الكمية',
                    hintText: 'مثال: 310',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: draft.priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'السعر (ج.س)',
                    hintText: '7000',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: draft.bonusController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(7),
            ],
            decoration: const InputDecoration(
              labelText: 'بونص إضافي (اختياري)',
              hintText: 'مثال: 50',
              prefixText: '+ ',
              helperText: 'اتركه فارغاً إذا لم توجد كمية إضافية.',
            ),
          ),
        ],
      ),
    );
  }
}
