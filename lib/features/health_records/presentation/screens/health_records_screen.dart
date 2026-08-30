import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/constrained_page.dart';
import '../../../../core/widgets/sparkle_ui.dart';
import '../../data/models/health_record.dart';
import '../../providers/health_record_providers.dart';
import '../widgets/health_record_card.dart';

class HealthRecordsScreen extends ConsumerStatefulWidget {
  const HealthRecordsScreen({super.key});

  @override
  ConsumerState<HealthRecordsScreen> createState() =>
      _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends ConsumerState<HealthRecordsScreen> {
  HealthRecordType? _filter;

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(healthRecordsProvider);
    return Scaffold(
      body: records.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SparkleLoadingState(),
          ),
        ),
        error: (_, _) =>
            _RecordsError(onRetry: () => ref.invalidate(healthRecordsProvider)),
        data: (records) {
          final visible = _filter == null
              ? records
              : records
                    .where((record) => record.recordType == _filter)
                    .toList();
          return ConstrainedPage(
            maxWidth: 1100,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SparklePageHeader(
                  title: 'Health records',
                  subtitle:
                      'Reports, prescriptions and visit notes in one private place.',
                  action: context.isTablet
                      ? FilledButton.icon(
                          onPressed: () => context.push(AppRoutes.uploadRecord),
                          icon: const Icon(Icons.add),
                          label: const Text('Add health record'),
                        )
                      : null,
                ),
                const SizedBox(height: 28),
                if (records.isEmpty)
                  const _EmptyRecords()
                else ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          key: const Key('recordFilter'),
                          label: const Text('All'),
                          selected: _filter == null,
                          onSelected: (_) => setState(() => _filter = null),
                        ),
                        for (final type in HealthRecordType.values)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(type.label),
                              selected: _filter == type,
                              onSelected: (_) => setState(() => _filter = type),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (visible.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('No records match this filter.'),
                      ),
                    )
                  else if (context.isDesktop)
                    SparkleCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          const _RecordHeader(),
                          for (final record in visible)
                            _RecordRow(record: record),
                        ],
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = context.isTablet ? 2 : 1;
                        const gap = 12.0;
                        final width =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final record in visible)
                              SizedBox(
                                width: width,
                                child: HealthRecordCard(
                                  record: record,
                                  onTap: () => context.push(
                                    AppRoutes.healthRecord(record.id),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton:
          !context.isTablet && records.value?.isNotEmpty == true
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.uploadRecord),
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Add record'),
            )
          : null,
    );
  }
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

  @override
  Widget build(BuildContext context) {
    return SparkleEmptyState(
      icon: Icons.folder_copy_outlined,
      title: 'No health records yet.',
      message:
          "Keep reports, prescriptions, and visit notes together so they're easier to find when you need them.",
      action: FilledButton(
        onPressed: () => context.push(AppRoutes.uploadRecord),
        child: const Text('Upload a health record'),
      ),
    );
  }
}

class _RecordHeader extends StatelessWidget {
  const _RecordHeader();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    child: Row(
      children: [
        SizedBox(width: 42),
        Expanded(flex: 3, child: Text('RECORD')),
        Expanded(flex: 2, child: Text('TYPE')),
        Expanded(flex: 2, child: Text('DATE')),
        Expanded(flex: 2, child: Text('DOCTOR / CLINIC')),
        SizedBox(width: 32),
      ],
    ),
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});
  final HealthRecord record;
  @override
  Widget build(BuildContext context) => InkWell(
    hoverColor: Theme.of(
      context,
    ).colorScheme.primaryContainer.withValues(alpha: .35),
    onTap: () => context.push(AppRoutes.healthRecord(record.id)),
    child: Container(
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE5E7E4))),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 42,
            child: SparkleIconTile(icon: Icons.description_outlined, size: 36),
          ),
          Expanded(
            flex: 3,
            child: Text(
              record.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Expanded(flex: 2, child: Text(record.recordType.label)),
          Expanded(
            flex: 2,
            child: Text(DateFormat.yMMMd().format(record.recordDate)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              record.doctorOrClinicName ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 32, child: Icon(Icons.chevron_right)),
        ],
      ),
    ),
  );
}

class _RecordsError extends StatelessWidget {
  const _RecordsError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("We couldn't load your health records."),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
