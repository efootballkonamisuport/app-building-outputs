import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final HabitStore store;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
    bool destructive = false,
  }) async {
    final scheme = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _clearToday(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: "Clear today's checkmarks?",
      message:
          'Every habit will be unchecked for today. Past days stay as they are.',
      action: 'Clear',
    );
    if (!confirmed || !context.mounted) return;
    store.clearToday();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Today\'s checkmarks cleared')),
      );
  }

  Future<void> _resetDemo(BuildContext context) async {
    final confirmed = await _confirm(
      context,
      title: 'Reset demo habits?',
      message:
          'This restores the sample habits and their history, replacing your current checklist.',
      action: 'Reset',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    store.resetDemoData();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Demo habits restored')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: <Widget>[
              _SectionLabel(label: 'Preferences'),
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: const Text('Haptic feedback'),
                  subtitle:
                      const Text('A gentle tap when you check off a habit'),
                  value: store.hapticsEnabled,
                  onChanged: store.setHapticsEnabled,
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel(label: 'Data'),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.restart_alt_rounded),
                      title: const Text("Clear today's checkmarks"),
                      subtitle: const Text('Start the day fresh'),
                      onTap: () => _clearToday(context),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.refresh_rounded),
                      title: const Text('Reset demo habits'),
                      subtitle: const Text('Restore the sample checklist'),
                      onTap: () => _resetDemo(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel(label: 'About'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.checklist_rounded,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Load 0-0',
                                  style: theme.textTheme.titleLarge,
                                ),
                                Text(
                                  'Version 1.0.0',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'A simple habit tracker with a daily checklist. '
                        'Everything stays on this device and starts fresh when the app restarts.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
