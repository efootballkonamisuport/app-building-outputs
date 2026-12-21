import 'package:flutter/material.dart';

import '../app_settings.dart';
import '../habit_store.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.store,
    required this.settings,
  });

  final HabitStore store;
  final AppSettings settings;

  Future<void> _confirmRestore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore starter habits?'),
        content: const Text(
          'This replaces all current habits with the three starter habits and their sample history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    store.restoreStarterHabits();
    settings.successFeedback();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Starter habits restored')),
      );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all habits?'),
        content: const Text(
          'This removes every habit and its check-off history from this session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    store.clearAll();
    settings.tapFeedback();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('All habits cleared')),
      );
  }

  Widget _themeChip(
    BuildContext context, {
    required ThemeMode mode,
    required String label,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final selected = settings.themeMode == mode;
    final foreground = selected ? scheme.onPrimaryContainer : scheme.onSurface;

    return ChoiceChip(
      avatar: Icon(icon, size: 18, color: foreground),
      label: Text(label),
      labelStyle: TextStyle(color: foreground, fontWeight: FontWeight.w600),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.primaryContainer,
      onSelected: (_) {
        settings.themeMode = mode;
        settings.tapFeedback();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([store, settings]),
      builder: (context, _) {
        final habitCount = store.totalCount;

        return CustomScrollView(
          slivers: [
            const SliverAppBar.large(
              title: Text('Settings'),
              pinned: true,
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList.list(
                children: [
                  const SectionHeader(title: 'Appearance'),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'System follows your device setting. Light and dark both keep text easy to read.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _themeChip(
                              context,
                              mode: ThemeMode.system,
                              label: 'System',
                              icon: Icons.brightness_auto_rounded,
                            ),
                            _themeChip(
                              context,
                              mode: ThemeMode.light,
                              label: 'Light',
                              icon: Icons.light_mode_rounded,
                            ),
                            _themeChip(
                              context,
                              mode: ThemeMode.dark,
                              label: 'Dark',
                              icon: Icons.dark_mode_rounded,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Feedback'),
                  const SizedBox(height: 10),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      secondary: Icon(
                        Icons.vibration_rounded,
                        color: scheme.primary,
                      ),
                      title: const Text('Haptic feedback'),
                      subtitle: const Text(
                        'A light vibration when you check off a habit',
                      ),
                      value: settings.haptics,
                      onChanged: (value) {
                        settings.haptics = value;
                        if (value) settings.successFeedback();
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Habits'),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Starter checklist',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          habitCount == 0
                              ? 'You have no habits right now. Restore the three starter habits to try the app again.'
                              : 'Replace your current $habitCount ${habitCount == 1 ? 'habit' : 'habits'} with the original three starter habits and their sample history.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _confirmRestore(context),
                            icon: const Icon(Icons.auto_awesome_rounded),
                            label: const Text('Restore starter habits'),
                          ),
                        ),
                        if (habitCount > 0) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmClear(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: scheme.error,
                                side: BorderSide(
                                  color: scheme.error.withValues(alpha: 0.6),
                                ),
                              ),
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Clear all habits'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'About'),
                  const SizedBox(height: 10),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            foregroundColor: scheme.onPrimaryContainer,
                            child: const Icon(Icons.spa_rounded),
                          ),
                          title: const Text('Stress 29'),
                          subtitle: const Text(
                            'A simple daily habit checklist',
                          ),
                        ),
                        const Divider(height: 1),
                        const ListTile(
                          leading: Icon(Icons.info_outline_rounded),
                          title: Text('Version'),
                          trailing: Text('1.0.0'),
                        ),
                        const Divider(height: 1),
                        const ListTile(
                          leading: Icon(Icons.lock_outline_rounded),
                          title: Text('Your data'),
                          subtitle: Text(
                            'Habits stay on this device for this session only and are never sent anywhere.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
