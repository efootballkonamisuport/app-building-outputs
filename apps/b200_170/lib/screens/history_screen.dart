import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final history = store.history;
        return Scaffold(
          appBar: AppBar(title: const Text('History')),
          body: history.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_note,
                          size: 64,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No finished workouts yet',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Finish a workout from the home screen and it will '
                          'appear here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final session = history[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.fitness_center,
                            size: 20,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(formatDate(session.date)),
                        subtitle: Text(
                          '${session.exercises.length} exercises · '
                          '${session.totalSets} sets · '
                          '${session.totalReps} reps · '
                          '${formatWeight(session.totalVolume)} kg',
                        ),
                        children: [
                          for (final exercise in session.exercises)
                            ListTile(
                              dense: true,
                              title: Text(exercise.name),
                              subtitle: Text(
                                exercise.sets.isEmpty
                                    ? 'No sets'
                                    : exercise.sets
                                        .map(
                                          (item) =>
                                              '${formatWeight(item.weight)}×'
                                              '${item.reps}',
                                        )
                                        .join('  ·  '),
                              ),
                              trailing: Text('${exercise.totalSets} sets'),
                            ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
