import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../data/models/health_record.dart';
import '../../providers/health_record_providers.dart';

class DashboardHealthRecordsSection extends ConsumerWidget {
  const DashboardHealthRecordsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(latestHealthRecordProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Health records',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.records),
              child: const Text('View records'),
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
              title: const Text("We couldn't load your recent health record."),
              trailing: TextButton(
                onPressed: () => ref.invalidate(healthRecordsProvider),
                child: const Text('Try again'),
              ),
            ),
          ),
          data: (record) => record == null
              ? Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('No health records yet'),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => context.push(AppRoutes.uploadRecord),
                          icon: const Icon(Icons.upload_file_outlined),
                          label: const Text('Upload report'),
                        ),
                      ],
                    ),
                  ),
                )
              : Card(
                  child: ListTile(
                    onTap: () =>
                        context.push(AppRoutes.healthRecord(record.id)),
                    title: const Text('Recent health record'),
                    subtitle: Text(
                      '${record.title}\n${record.recordType.label} • ${DateFormat.MMMd().format(record.recordDate)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.uploadRecord),
          icon: const Icon(Icons.upload_file_outlined),
          label: const Text('Upload report'),
        ),
      ],
    );
  }
}
