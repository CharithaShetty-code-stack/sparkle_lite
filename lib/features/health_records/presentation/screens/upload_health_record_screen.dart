import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../../../core/widgets/constrained_page.dart';
import '../../../../core/widgets/sparkle_ui.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../data/models/health_file.dart';
import '../../data/models/health_record.dart';
import '../../data/repositories/health_record_repository.dart';
import '../../providers/health_record_providers.dart';

class UploadHealthRecordScreen extends ConsumerStatefulWidget {
  const UploadHealthRecordScreen({super.key});

  @override
  ConsumerState<UploadHealthRecordScreen> createState() =>
      _UploadHealthRecordScreenState();
}

class _UploadHealthRecordScreenState
    extends ConsumerState<UploadHealthRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _doctorController = TextEditingController();
  final _notesController = TextEditingController();
  SelectedHealthFile? _file;
  HealthRecordType? _recordType;
  DateTime _recordDate = DateTime.now();
  UploadStage? _stage;
  double? _progress;
  String? _fileError;
  String? _error;
  bool get _uploading => _stage != null;

  @override
  void dispose() {
    _titleController.dispose();
    _doctorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: supportedHealthRecordExtensions.toList(),
    );
    if (picked == null || !mounted) return;
    final fileSize = await picked.length();
    final validation = validateHealthFile(
      extension: picked.extension,
      size: fileSize,
    );
    if (validation != null) {
      setState(() {
        _file = null;
        _fileError = validation;
      });
      return;
    }
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final extension = picked.extension!.toLowerCase();
    setState(() {
      _file = SelectedHealthFile(
        name: picked.name,
        bytes: bytes,
        extension: extension,
        mimeType: healthFileMimeType(extension),
      );
      _fileError = null;
    });
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _recordDate,
      firstDate: DateTime(DateTime.now().year - 50),
      lastDate: DateTime.now(),
    );
    if (selected != null && mounted) setState(() => _recordDate = selected);
  }

  Future<void> _upload() async {
    final validForm = _formKey.currentState!.validate();
    if (_file == null) {
      setState(() => _fileError = 'Choose a health record file.');
    }
    if (!validForm || _file == null) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final doctor = _doctorController.text.trim();
    final notes = _notesController.text.trim();
    setState(() {
      _stage = UploadStage.preparing;
      _error = null;
      _progress = null;
    });
    try {
      final id = await ref
          .read(healthRecordRepositoryProvider)
          .uploadRecord(
            HealthRecordDraft(
              userId: user.uid,
              title: _titleController.text.trim(),
              recordType: _recordType!,
              recordDate: _recordDate,
              doctorOrClinicName: doctor.isEmpty ? null : doctor,
              notes: notes.isEmpty ? null : notes,
              file: _file!,
            ),
            onProgress: (stage, progress) {
              if (mounted) {
                setState(() {
                  _stage = stage;
                  _progress = progress;
                });
              }
            },
          );
      if (mounted) context.go(AppRoutes.healthRecord(id));
    } catch (error) {
      if (mounted) {
        setState(() => _error = _safeUploadError(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          _stage = null;
          _progress = null;
        });
      }
    }
  }

  String _safeUploadError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('network') || text.contains('unavailable')) {
      return 'Check your connection and try again.';
    }
    return "We couldn't upload this health record. Please try again.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const SparkleBackButton(fallbackRoute: AppRoutes.records),
        title: const Text('Add health record'),
      ),
      body: ConstrainedPage(
        maxWidth: 700,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add a private health document',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'PDF, JPG, PNG, or HEIC • Maximum 10 MB',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _UploadDropZone(
                key: const Key('pickHealthFile'),
                file: _file,
                enabled: !_uploading,
                onPick: _pickFile,
                onRemove: () => setState(() => _file = null),
              ),
              if (_fileError case final error?) ...[
                const SizedBox(height: 6),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('recordTitle'),
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Record title'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Record title is required.'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<HealthRecordType>(
                key: const Key('recordType'),
                initialValue: _recordType,
                decoration: const InputDecoration(labelText: 'Record type'),
                validator: (value) =>
                    value == null ? 'Select a record type.' : null,
                items: [
                  for (final type in HealthRecordType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: _uploading
                    ? null
                    : (value) => setState(() => _recordType = value),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _uploading ? null : _chooseDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  'Record date: ${DateFormat.yMMMMd().format(_recordDate)}',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _doctorController,
                decoration: const InputDecoration(
                  labelText: 'Doctor or clinic name (optional)',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Private notes (optional)',
                  helperText:
                      'Only add details you want saved with this record.',
                ),
              ),
              if (_stage case final stage?) ...[
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  value: stage == UploadStage.uploading ? _progress : null,
                ),
                const SizedBox(height: 8),
                Text(switch (stage) {
                  UploadStage.preparing => 'Preparing upload…',
                  UploadStage.uploading =>
                    _progress == null
                        ? 'Uploading…'
                        : 'Uploading ${(_progress! * 100).round()}%',
                  UploadStage.saving => 'Saving record details…',
                }),
              ],
              if (_error case final error?) ...[
                const SizedBox(height: 16),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('uploadHealthRecord'),
                onPressed: _uploading ? null : _upload,
                child: const Text('Upload health record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadDropZone extends StatelessWidget {
  const _UploadDropZone({
    required this.file,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
    super.key,
  });
  final SelectedHealthFile? file;
  final bool enabled;
  final VoidCallback onPick, onRemove;
  @override
  Widget build(BuildContext context) {
    final selected = file;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: selected == null
            ? Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: .28)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected == null
              ? Theme.of(context).colorScheme.primary.withValues(alpha: .35)
              : Theme.of(context).dividerColor,
          width: 1.2,
        ),
      ),
      child: selected == null
          ? InkWell(
              onTap: enabled ? onPick : null,
              borderRadius: BorderRadius.circular(18),
              child: Column(
                children: [
                  const SparkleIconTile(
                    icon: Icons.upload_file_outlined,
                    size: 52,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Choose a health record',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'PDF, JPG, PNG or HEIC · up to 10 MB',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : Row(
              children: [
                SparkleIconTile(
                  icon: selected.extension == 'pdf'
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                  size: 48,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selected.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${selected.extension.toUpperCase()} · ${(selected.size / (1024 * 1024)).toStringAsFixed(1)} MB',
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove file',
                  onPressed: enabled ? onRemove : null,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
    );
  }
}
