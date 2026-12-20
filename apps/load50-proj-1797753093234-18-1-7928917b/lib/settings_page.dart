import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_tracker_controller.dart';
import 'shared_widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.controller});

  final HabitTrackerController controller;

  Future<void> _restoreSamples(BuildContext context) async {
    if (controller.hasHabits) {
      final bool confirmed = await showConfirmDialog(
        context,
        title: 'Restore sample habits?',
        message:
            'This replaces your current habits and check-ins with the four starter habits and their demo history.',
        confirmLabel: 'Restore samples',
        cancelLabel: 'Keep my data',
      );
      if (!confirmed) return;
    }
    controller.restoreSamples();
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Sample habits restored.')),
      );
  }

  Future<void> _clearAll(BuildContext context) async {
    if (!controller.hasHabits) return;
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Clear all habits?',
      message:
          'Every habit and check-in will be removed. This cannot be undone.',
      confirmLabel: 'Clear everything',
      cancelLabel: 'Keep my habits',
      destructive: true,
    );
    if (!confirmed) return;
    controller.clearAll();
    HapticFeedback.mediumImpact();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('All habits cleared. Your checklist is a blank slate.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final ColorScheme scheme = Theme.of(context).colorScheme;
        final TextTheme textTheme = Theme.of(context).textTheme;
        final bool hasHabits = controller.hasHabits;

        return CustomScrollView(
          key: const PageStorageKey<String>('settings-scroll'),
          primary: false,
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Settings')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  _SettingsCard(
                    icon: Icons.brightness_auto_rounded,
                    title: 'Appearance',
                    children: <Widget>[
                      Text('Follows your device', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Load 18-1 switches between light and dark colors to match your system setting. Text stays easy to read at larger sizes.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const InfoPill(
                        icon: Icons.contrast_rounded,
                        label: 'System theme',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsCard(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Sample data',
                    children: <Widget>[
                      Text(
                        hasHabits
                            ? 'Bring back the four starter habits and their demo history. This replaces your current habits and check-ins.'
                            : 'Load the four starter habits and a week of demo history to explore the app.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _restoreSamples(context),
                          icon: const Icon(Icons.restore_rounded),
                          label: const Text('Restore sample data'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsCard(
                    icon: Icons.delete_sweep_rounded,
                    title: 'Clear data',
                    children: <Widget>[
                      Text(
                        'Remove every habit and check-in from this device. This cannot be undone.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              hasHabits ? () => _clearAll(context) : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.error,
                            side: BorderSide(
                              color: hasHabits
                                  ? scheme.error.withValues(alpha: 0.6)
                                  : scheme.outlineVariant,
                            ),
                            disabledForegroundColor:
                                scheme.onSurface.withValues(alpha: 0.38),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Clear all habits'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _AboutCard(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: appCardDecoration(scheme),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: appCardDecoration(scheme, color: scheme.surfaceContainerHigh),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.fact_check_rounded,
                  size: 30,
                  color: scheme.onPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Load 18-1', style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      'Version 1.0.0',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'A calm daily checklist for the habits that matter. Small steps, every day.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
