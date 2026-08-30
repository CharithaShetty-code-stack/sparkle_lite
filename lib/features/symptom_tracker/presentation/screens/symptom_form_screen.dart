import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router.dart';
import '../../../../core/widgets/constrained_page.dart';
import '../../../../core/widgets/sparkle_ui.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../data/models/symptom_log.dart';
import '../../data/models/symptom_validation.dart';
import '../../providers/symptom_providers.dart';

class AddSymptomScreen extends StatelessWidget {
  const AddSymptomScreen({super.key});

  @override
  Widget build(BuildContext context) => const SymptomFormScreen();
}

class EditSymptomScreen extends ConsumerWidget {
  const EditSymptomScreen({required this.logId, super.key});

  final String logId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(symptomLogProvider(logId))
        .when(
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => Scaffold(
            appBar: AppBar(
              leading: const SparkleBackButton(
                fallbackRoute: AppRoutes.symptoms,
              ),
            ),
            body: const Center(
              child: Text("We couldn't load this health log."),
            ),
          ),
          data: (log) => log == null
              ? Scaffold(
                  appBar: AppBar(
                    leading: const SparkleBackButton(
                      fallbackRoute: AppRoutes.symptoms,
                    ),
                  ),
                  body: const Center(
                    child: Text('This health log is no longer available.'),
                  ),
                )
              : SymptomFormScreen(key: ValueKey(log.id), existingLog: log),
        );
  }
}

class SymptomFormScreen extends ConsumerStatefulWidget {
  const SymptomFormScreen({this.existingLog, super.key});

  final SymptomLog? existingLog;

  @override
  ConsumerState<SymptomFormScreen> createState() => _SymptomFormScreenState();
}

class _SymptomFormScreenState extends ConsumerState<SymptomFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _notesController;
  late DateTime _date;
  late PeriodStatus? _periodStatus;
  late FlowLevel? _flowLevel;
  late int _painLevel;
  late Mood? _mood;
  late Set<SymptomType> _symptoms;
  bool _saving = false;
  bool _deleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;
    _date = log?.date ?? DateTime.now();
    _periodStatus = log?.periodStatus;
    _flowLevel = log?.flowLevel;
    _painLevel = log?.painLevel ?? 0;
    _mood = log?.mood;
    _symptoms = {...?log?.symptoms};
    _notesController = TextEditingController(text: log?.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateTime.now().year - 10),
      lastDate: DateTime.now(),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final notes = _notesController.text.trim();
    final log = SymptomLog(
      id: widget.existingLog?.id ?? '',
      userId: user.uid,
      date: _date,
      periodStatus: _periodStatus!,
      flowLevel: _flowLevel!,
      painLevel: _painLevel,
      mood: _mood!,
      symptoms: _symptoms.toList()..sort((a, b) => a.index.compareTo(b.index)),
      notes: notes.isEmpty ? null : notes,
      createdAt: widget.existingLog?.createdAt,
      updatedAt: widget.existingLog?.updatedAt,
    );
    try {
      final repository = ref.read(symptomRepositoryProvider);
      if (widget.existingLog == null) {
        await repository.createLog(log);
      } else {
        await repository.updateLog(log);
      }
      if (mounted) context.go(AppRoutes.symptoms);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = "We couldn't save this health log. Please try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final log = widget.existingLog;
    if (log == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this health log?'),
        content: const Text('This action cannot be undone.'),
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
      await ref.read(symptomRepositoryProvider).deleteLog(log.userId, log.id);
      if (mounted) context.go(AppRoutes.symptoms);
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = "We couldn't delete this health log. Please try again.",
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existingLog != null;
    final busy = _saving || _deleting;
    return Scaffold(
      appBar: AppBar(
        leading: const SparkleBackButton(fallbackRoute: AppRoutes.symptoms),
        title: Text(editing ? 'Edit health log' : 'New health log'),
      ),
      body: ConstrainedPage(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FormSection(
                title: 'Date',
                child: OutlinedButton.icon(
                  onPressed: busy ? null : _chooseDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(DateFormat.yMMMMd().format(_date)),
                ),
              ),
              _FormSection(
                title: 'Period',
                child: Column(
                  children: [
                    DropdownButtonFormField<PeriodStatus>(
                      key: const Key('periodStatus'),
                      initialValue: _periodStatus,
                      decoration: const InputDecoration(
                        labelText: 'Period status',
                      ),
                      validator: validatePeriodStatus,
                      items: [
                        for (final value in PeriodStatus.values)
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          ),
                      ],
                      onChanged: busy
                          ? null
                          : (value) {
                              setState(() {
                                _periodStatus = value;
                                if (value != null) {
                                  _flowLevel = resolveFlowForStatus(
                                    value,
                                    _flowLevel,
                                  );
                                }
                              });
                            },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<FlowLevel>(
                      key: ValueKey((_periodStatus, _flowLevel)),
                      initialValue: _flowLevel,
                      decoration: const InputDecoration(
                        labelText: 'Flow level',
                      ),
                      validator: (value) => validateFlow(_periodStatus, value),
                      items: [
                        for (final value in allowedFlowLevels(_periodStatus))
                          DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          ),
                      ],
                      onChanged:
                          busy ||
                              _periodStatus == null ||
                              _periodStatus == PeriodStatus.noPeriod
                          ? null
                          : (value) => setState(() => _flowLevel = value),
                    ),
                  ],
                ),
              ),
              _FormSection(
                title: 'Pain',
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$_painLevel / 10',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('No pain', style: TextStyle(fontSize: 12)),
                        Text('Severe', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                    Semantics(
                      label: 'Pain level',
                      value: '$_painLevel out of 10',
                      child: Slider(
                        value: _painLevel.toDouble(),
                        min: 0,
                        max: 10,
                        divisions: 10,
                        label: '$_painLevel',
                        onChanged: busy
                            ? null
                            : (value) =>
                                  setState(() => _painLevel = value.round()),
                      ),
                    ),
                  ],
                ),
              ),
              _FormSection(
                title: 'Mood',
                child: DropdownButtonFormField<Mood>(
                  key: const Key('mood'),
                  initialValue: _mood,
                  decoration: const InputDecoration(labelText: 'Mood'),
                  validator: validateMood,
                  items: [
                    for (final value in Mood.values)
                      DropdownMenuItem(value: value, child: Text(value.label)),
                  ],
                  onChanged: busy
                      ? null
                      : (value) => setState(() => _mood = value),
                ),
              ),
              _FormSection(
                title: 'Symptoms (optional)',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final symptom in SymptomType.values)
                      FilterChip(
                        label: Text(symptom.label),
                        selected: _symptoms.contains(symptom),
                        onSelected: busy
                            ? null
                            : (selected) => setState(
                                () => selected
                                    ? _symptoms.add(symptom)
                                    : _symptoms.remove(symptom),
                              ),
                      ),
                  ],
                ),
              ),
              _FormSection(
                title: 'Notes (optional)',
                child: TextFormField(
                  controller: _notesController,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: 'Add anything you would like to remember.',
                  ),
                ),
              ),
              if (_error case final error?) ...[
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton(
                key: const Key('saveSymptomLog'),
                onPressed: busy ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save health log'),
              ),
              if (editing) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(_deleting ? 'Deleting…' : 'Delete health log'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: SparkleCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
