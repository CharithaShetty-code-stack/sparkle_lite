import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../providers/symptom_providers.dart';
import 'symptom_log_card.dart';

class DashboardSymptomSection extends ConsumerWidget {
  const DashboardSymptomSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestSymptomLogProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Symptom tracking',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.symptoms),
              child: const Text('View history'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        latest.when(
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => Card(
            child: ListTile(
              title: const Text("We couldn't load your latest health log."),
              trailing: TextButton(
                onPressed: () => ref.invalidate(symptomLogsProvider),
                child: const Text('Try again'),
              ),
            ),
          ),
          data: (log) => log == null
              ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('No symptom logs yet'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => context.push(AppRoutes.addSymptom),
                          icon: const Icon(Icons.add),
                          label: const Text('Log symptom'),
                        ),
                      ],
                    ),
                  ),
                )
              : SymptomLogCard(
                  title: 'Latest health log',
                  log: log,
                  onTap: () => context.push(AppRoutes.editSymptom(log.id)),
                ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.addSymptom),
          icon: const Icon(Icons.add),
          label: const Text('Log symptom'),
        ),
      ],
    );
  }
}
