import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

Future<HabitDraft?> showAddHabitSheet(BuildContext context) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) => const _AddHabitSheet(),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet();

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  IconData _icon = habitIconChoices.first.icon;
  Color _color = habitColorChoices.first.color;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSave) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      HabitDraft(
        name: _controller.text.trim(),
        icon: _icon,
        color: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Name it, then pick an icon and a color that feels like you.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HabitIconChoice choice in habitIconChoices)
                  Tooltip(
                    message: choice.label,
                    child: ChoiceChip(
                      label: Icon(
                        choice.icon,
                        size: 22,
                        color: _icon == choice.icon
                            ? scheme.onSecondaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      selected: _icon == choice.icon,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _icon = choice.icon);
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (final HabitColorChoice choice in habitColorChoices)
                  Semantics(
                    label: '${choice.label} color',
                    selected: _color == choice.color,
                    button: true,
                    child: Tooltip(
                      message: choice.label,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _color = choice.color);
                        },
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: choice.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _color == choice.color
                                  ? scheme.onSurface
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _color == choice.color
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 22)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canSave ? _submit : null,
                icon: const Icon(Icons.check),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
