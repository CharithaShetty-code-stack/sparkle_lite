import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router.dart';
import '../../../../core/widgets/constrained_page.dart';
import '../../../../core/widgets/sparkle_ui.dart';
import '../../data/models/health_record.dart';
import '../../providers/health_record_providers.dart';

class HealthRecordDetailScreen extends ConsumerWidget {
  const HealthRecordDetailScreen({required this.recordId, super.key});

  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(healthRecordProvider(recordId));
    return Scaffold(
      appBar: AppBar(
        leading: const SparkleBackButton(fallbackRoute: AppRoutes.records),
        title: const Text('Health record'),
      ),
      body: record.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SparkleLoadingState(lines: 2),
          ),
        ),
        error: (_, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SparkleErrorState(),
          ),
        ),
        data: (record) => record == null
            ? const Center(
                child: Text('This health record is no longer available.'),
              )
            : _RecordDetail(record: record),
      ),
    );
  }
}

class _RecordDetail extends ConsumerStatefulWidget {
  const _RecordDetail({required this.record});
  final HealthRecord record;

  @override
  ConsumerState<_RecordDetail> createState() => _RecordDetailState();
}

class _RecordDetailState extends ConsumerState<_RecordDetail> {
  bool _deleting = false;
  String? _error;

  Future<void> _openFile() async {
    final record = widget.record;
    if (!record.hasOpenableFileUrl) {
      if (mounted) {
        setState(
          () => _error =
              'This demo upload keeps the file details only. The original file cannot be reopened from this device.',
        );
      }
      return;
    }

    setState(() => _error = null);
    try {
      final uri = Uri.parse(record.fileUrl);
      final supported = await canLaunchUrl(uri);
      final opened =
          supported &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        setState(
          () => _error =
              "We couldn't find an app that can open this file. You can try again after installing a compatible viewer.",
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              "We couldn't open this file safely. Please try again later.",
        );
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this health record?'),
        content: const Text(
          'The uploaded file and its saved details will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref
          .read(healthRecordRepositoryProvider)
          .deleteRecord(widget.record);
      if (mounted) context.go(AppRoutes.records);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              "We couldn't delete this health record. Please try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    return ConstrainedPage(
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SparklePageHeader(
            title: record.title,
            subtitle:
                '${record.recordType.label} · ${DateFormat.yMMMMd().format(record.recordDate)}',
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 24),
          SparkleCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ATTACHED FILE',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 14),
                _DetailRow(label: 'File', value: record.fileName),
                _DetailRow(label: 'File type', value: record.mimeType),
                if (record.doctorOrClinicName case final name?)
                  _DetailRow(label: 'Doctor or clinic', value: name),
                if (record.createdAt case final date?)
                  _DetailRow(
                    label: 'Uploaded',
                    value: DateFormat.yMMMd().add_jm().format(date),
                  ),
                if (record.notes case final notes?) ...[
                  const Divider(height: 28),
                  Text(
                    'Private notes',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  SelectableText(notes),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _deleting ? null : _openFile,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open file'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _deleting ? null : _delete,
            icon: const Icon(Icons.delete_outline),
            label: Text(_deleting ? 'Deleting…' : 'Delete health record'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 12),
            SparkleCard(
              tint: Theme.of(
                context,
              ).colorScheme.errorContainer.withValues(alpha: .45),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(error)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 3),
          SelectableText(value),
        ],
      ),
    );
  }
}
