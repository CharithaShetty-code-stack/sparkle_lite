import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/widgets/constrained_page.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/health_profile.dart';
import '../providers/profile_providers.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  static const _conditionOptions = [
    'PCOS',
    'Thyroid',
    'Diabetes',
    'Endometriosis',
    'Other',
  ];
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _medicationsController = TextEditingController();
  final Set<String> _conditions = {};
  AgeRange _ageRange = AgeRange.age25To34;
  LifeStage _lifeStage = LifeStage.generalWellness;
  MenstrualCycleStatus? _cycleStatus;
  bool _hideSensitiveDetails = true;
  bool _genericNotifications = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nicknameController.dispose();
    _medicationsController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final wasCompleted =
        ref.read(currentProfileProvider).value?.profileCompleted == true;
    setState(() {
      _saving = true;
      _error = null;
    });
    final medications = _medicationsController.text.trim();
    final profile = HealthProfile(
      uid: user.uid,
      nickname: _nicknameController.text.trim(),
      ageRange: _ageRange,
      lifeStage: _lifeStage,
      menstrualCycleStatus: _cycleStatus,
      knownConditions: _conditions.toList()..sort(),
      currentMedications: medications.isEmpty ? null : medications,
      hideSensitiveDashboardDetails: _hideSensitiveDetails,
      useGenericNotificationText: _genericNotifications,
      profileCompleted: true,
    );
    try {
      await ref.read(profileRepositoryProvider).saveCompletedProfile(profile);
      ref.invalidate(currentProfileProvider);
      if (mounted) {
        context.go(wasCompleted ? AppRoutes.profile : AppRoutes.dashboard);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'We could not save your profile. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstrainedPage(
        maxWidth: 760,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (Navigator.canPop(context)) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: BackButton(onPressed: context.pop),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                'Set up your health profile',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Share only what feels useful. Optional details can be skipped.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              TextFormField(
                key: const Key('nicknameField'),
                controller: _nicknameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nickname / preferred name',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Preferred name is required.'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AgeRange>(
                initialValue: _ageRange,
                decoration: const InputDecoration(labelText: 'Age range'),
                items: [
                  for (final item in AgeRange.values)
                    DropdownMenuItem(value: item, child: Text(item.label)),
                ],
                onChanged: (value) =>
                    setState(() => _ageRange = value ?? _ageRange),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<LifeStage>(
                initialValue: _lifeStage,
                decoration: const InputDecoration(labelText: 'Life stage'),
                items: [
                  for (final item in LifeStage.values)
                    DropdownMenuItem(value: item, child: Text(item.label)),
                ],
                onChanged: (value) =>
                    setState(() => _lifeStage = value ?? _lifeStage),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MenstrualCycleStatus?>(
                initialValue: _cycleStatus,
                decoration: const InputDecoration(
                  labelText: 'Menstrual cycle status (optional)',
                ),
                items: [
                  for (final item in MenstrualCycleStatus.values)
                    DropdownMenuItem<MenstrualCycleStatus?>(
                      value: item,
                      child: Text(item.label),
                    ),
                ],
                onChanged: (value) => setState(() => _cycleStatus = value),
              ),
              const SizedBox(height: 24),
              Text(
                'Known conditions (optional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Select only conditions identified by a qualified clinician.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final condition in _conditionOptions)
                    FilterChip(
                      label: Text(condition),
                      selected: _conditions.contains(condition),
                      onSelected: (selected) => setState(
                        () => selected
                            ? _conditions.add(condition)
                            : _conditions.remove(condition),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _medicationsController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Current medications (optional)',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Privacy defaults',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hide sensitive dashboard details'),
                subtitle: const Text(
                  'Keeps personal details out of the dashboard overview.',
                ),
                value: _hideSensitiveDetails,
                onChanged: (value) =>
                    setState(() => _hideSensitiveDetails = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use generic notification text'),
                subtitle: const Text(
                  'Notifications say “You have a health reminder.”',
                ),
                value: _genericNotifications,
                onChanged: (value) =>
                    setState(() => _genericNotifications = value),
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('saveProfile'),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save health profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
