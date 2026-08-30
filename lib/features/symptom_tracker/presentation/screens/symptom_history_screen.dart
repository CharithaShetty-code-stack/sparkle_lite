import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/constrained_page.dart';
import '../../../../core/widgets/sparkle_ui.dart';
import '../../providers/symptom_providers.dart';
import '../widgets/symptom_log_card.dart';

class SymptomHistoryScreen extends ConsumerWidget {
  const SymptomHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(symptomLogsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health logs'),
        actions: [
          IconButton(
            tooltip: 'Log a symptom',
            onPressed: () => context.push(AppRoutes.addSymptom),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: logs.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SparkleLoadingState(),
          ),
        ),
        error: (_, _) =>
            _HistoryError(onRetry: () => ref.invalidate(symptomLogsProvider)),
        data: (logs) {
          if (logs.isEmpty) return const _EmptyHistory();
          return ConstrainedPage(
            maxWidth: 1000,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = context.isTablet ? 2 : 1;
                const gap = 12.0;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final log in logs)
                      SizedBox(
                        width: width,
                        child: SymptomLogCard(
                          log: log,
                          onTap: () =>
                              context.push(AppRoutes.editSymptom(log.id)),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: logs.value?.isNotEmpty == true
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.addSymptom),
              icon: const Icon(Icons.add),
              label: const Text('Log symptom'),
            )
          : null,
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Icon(
                Icons.event_note_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'No health logs yet.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              Text(
                'Tracking small changes over time can make future doctor conversations easier.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.push(AppRoutes.addSymptom),
                child: const Text('Log a symptom'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("We couldn't load your health logs."),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
