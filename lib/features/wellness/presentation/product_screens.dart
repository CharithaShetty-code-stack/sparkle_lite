import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/widgets/constrained_page.dart';
import '../../../core/widgets/sparkle_ui.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../auth/providers/auth_providers.dart';
import '../../health_records/data/models/health_record.dart';
import '../../health_records/providers/health_record_providers.dart';
import '../../profile/data/health_profile.dart';
import '../../profile/providers/profile_providers.dart';
import '../../symptom_tracker/data/models/symptom_log.dart';
import '../../symptom_tracker/providers/symptom_providers.dart';
import '../data/doctor_summary_generator.dart';
import '../data/mock_health_engine.dart';
import '../data/wellness_models.dart';
import '../providers/wellness_providers.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});
  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  TimelineEventType? filter;
  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(symptomLogsProvider);
    final records = ref.watch(healthRecordsProvider);
    final wellness = ref.watch(wellnessProvider);
    return _Page(
      maxWidth: 920,
      title: 'Health timeline',
      subtitle: 'A chronological view of the details you choose to keep.',
      action: context.isTablet
          ? PopupMenuButton<TimelineEventType?>(
              tooltip: 'Filter timeline',
              onSelected: (v) => setState(() => filter = v),
              itemBuilder: (_) => [
                const PopupMenuItem(value: null, child: Text('All')),
                for (final type in TimelineEventType.values)
                  PopupMenuItem(value: type, child: Text(type.label)),
              ],
            )
          : null,
      child: logs.when(
        loading: () => const _LoadingCards(),
        error: (_, _) => const _SafeError(),
        data: (logs) => records.when(
          loading: () => const _LoadingCards(),
          error: (_, _) => const _SafeError(),
          data: (records) {
            final events = <TimelineEvent>[
              for (final log in logs)
                TimelineEvent(
                  id: log.id,
                  date: log.date,
                  type: TimelineEventType.symptom,
                  title: 'Symptom log',
                  summary:
                      'Pain ${log.painLevel}/10 · ${log.symptoms.isEmpty ? 'No symptoms selected' : log.symptoms.map((e) => e.label).join(' · ')}',
                ),
              for (final log in logs.where(
                (e) => e.periodStatus != PeriodStatus.noPeriod,
              ))
                TimelineEvent(
                  id: 'period-${log.id}',
                  date: log.date,
                  type: TimelineEventType.period,
                  title: log.periodStatus.label,
                  summary: '${log.flowLevel.label} flow',
                ),
              for (final item in records)
                TimelineEvent(
                  id: item.id,
                  date: item.recordDate,
                  type: TimelineEventType.healthRecord,
                  title: item.title,
                  summary: item.recordType.label,
                ),
              for (final item in wellness.insights)
                TimelineEvent(
                  id: item.id,
                  date: item.createdAt,
                  type: TimelineEventType.aiInsight,
                  title: 'Sparkle insight',
                  summary: item.summary,
                ),
              for (final item in wellness.summaries)
                TimelineEvent(
                  id: item.id,
                  date: item.createdAt,
                  type: TimelineEventType.doctorSummary,
                  title: 'Doctor visit summary',
                  summary: 'Prepared for a more organized conversation.',
                ),
            ]..sort((a, b) => b.date.compareTo(a.date));
            final visible = filter == null
                ? events
                : events.where((e) => e.type == filter).toList();
            if (events.isEmpty) {
              return const _Empty(
                icon: Icons.timeline_outlined,
                title: 'Your health timeline is ready',
                message:
                    'As you log symptoms, add records, and save insights, your story will appear here.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.start,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: filter == null,
                      onSelected: (_) => setState(() => filter = null),
                    ),
                    for (final type in TimelineEventType.values)
                      ChoiceChip(
                        label: Text(type.shortLabel),
                        selected: filter == type,
                        onSelected: (_) => setState(() => filter = type),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                if (visible.isEmpty)
                  const _Empty(
                    icon: Icons.filter_alt_off,
                    title: 'Nothing matches this filter',
                    message:
                        'Choose another event type to see more of your timeline.',
                  )
                else
                  for (final event in visible) _TimelineTile(event: event),
              ],
            );
          },
        ),
      ),
    );
  }
}

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});
  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  final selected = <String>{};
  InsightEntry? result;
  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(symptomLogsProvider);
    return _Page(
      title: 'Ask Sparkle',
      subtitle: 'Turn selected logs into a clear, educational summary.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Notice(
            icon: Icons.info_outline,
            text:
                'Sparkle provides educational summaries, not medical diagnoses.',
          ),
          const SizedBox(height: 20),
          Text(
            'Select recent health logs',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          logs.when(
            loading: () => const _LoadingCards(),
            error: (_, _) => const _SafeError(),
            data: (items) => items.isEmpty
                ? const _Empty(
                    icon: Icons.monitor_heart_outlined,
                    title: 'No health logs to review',
                    message:
                        'Add a health log first, then return to create an insight.',
                  )
                : Column(
                    children: [
                      for (final log in items.take(8))
                        CheckboxListTile(
                          value: selected.contains(log.id),
                          onChanged: (v) => setState(
                            () => v == true
                                ? selected.add(log.id)
                                : selected.remove(log.id),
                          ),
                          title: Text(DateFormat.yMMMd().format(log.date)),
                          subtitle: Text(
                            'Pain ${log.painLevel}/10 · ${log.symptoms.map((e) => e.label).join(', ')}',
                          ),
                          secondary: const Icon(Icons.event_note_outlined),
                        ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: selected.isEmpty
                            ? null
                            : () {
                                setState(
                                  () => result = createHealthInsight(
                                    items
                                        .where((e) => selected.contains(e.id))
                                        .toList(),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Create health insight'),
                      ),
                    ],
                  ),
          ),
          if (result case final insight?) ...[
            const SizedBox(height: 28),
            _InsightResult(
              insight: insight,
              onSave: () async {
                await ref.read(wellnessProvider.notifier).saveInsight(insight);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Insight saved to timeline')),
                  );
                  context.go(AppRoutes.timeline);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class DoctorVisitScreen extends ConsumerStatefulWidget {
  const DoctorVisitScreen({super.key});
  @override
  ConsumerState<DoctorVisitScreen> createState() => _DoctorVisitScreenState();
}

class _DoctorVisitScreenState extends ConsumerState<DoctorVisitScreen> {
  final notes = TextEditingController();
  final questions = TextEditingController(
    text:
        'Could these symptoms be related to my cycle?\nWhat should I keep tracking?',
  );
  String? summary;
  @override
  void dispose() {
    notes.dispose();
    questions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider).value;
    final logs = ref.watch(symptomLogsProvider).value ?? [];
    final records = ref.watch(healthRecordsProvider).value ?? [];
    return _Page(
      title: 'Prepare a doctor visit',
      subtitle:
          'Gather the details that may help you have a focused conversation.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Notice(
            icon: Icons.lock_outline,
            text:
                'You control what is included. Review the summary before sharing it.',
          ),
          const SizedBox(height: 20),
          _Section(
            title: 'Included information',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${logs.take(5).length} recent symptom logs'),
                Text('${records.take(5).length} recent health records'),
                Text(
                  profile?.currentMedications?.isNotEmpty == true
                      ? 'Current medications included'
                      : 'No medications listed',
                ),
              ],
            ),
          ),
          _Section(
            title: 'Questions to ask',
            child: TextField(
              controller: questions,
              minLines: 3,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'One question per line',
              ),
            ),
          ),
          _Section(
            title: 'Personal notes',
            child: TextField(
              controller: notes,
              minLines: 3,
              maxLines: 7,
              decoration: const InputDecoration(
                hintText: 'Anything you want to remember during the visit',
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: profile == null
                ? null
                : () => setState(
                    () => summary = generateDoctorSummary(
                      profile: profile,
                      logs: logs.take(5).toList(),
                      records: records.take(5).toList(),
                      questions: questions.text
                          .split('\n')
                          .where((e) => e.trim().isNotEmpty)
                          .toList(),
                      notes: notes.text,
                    ),
                  ),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Generate visit summary'),
          ),
          if (summary case final value?) ...[
            const SizedBox(height: 28),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SelectableText(value),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    await ref
                        .read(wellnessProvider.notifier)
                        .saveSummary(value);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Visit summary saved')),
                      );
                    }
                  },
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save to timeline'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: value));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Summary copied')),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy summary'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(wellnessProvider).privacy;
    void save(PrivacyPreferences value) {
      ref.read(wellnessProvider.notifier).savePrivacy(value);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Privacy preferences updated')),
      );
    }

    return _Page(
      title: 'Privacy & sharing',
      subtitle:
          'Choose how sensitive information appears and when sharing needs confirmation.',
      child: Column(
        children: [
          _Section(
            title: 'Dashboard privacy',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hide sensitive dashboard details'),
              value: p.hideSensitiveDashboardDetails,
              onChanged: (v) =>
                  save(p.copyWith(hideSensitiveDashboardDetails: v)),
            ),
          ),
          _Section(
            title: 'Notifications',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Use generic notification text'),
                  subtitle: const Text('“You have a health reminder.”'),
                  value: p.useGenericNotificationText,
                  onChanged: (v) => save(
                    p.copyWith(
                      useGenericNotificationText: v,
                      allowDetailedNotificationText: v
                          ? false
                          : p.allowDetailedNotificationText,
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Allow detailed notification text'),
                  value: p.allowDetailedNotificationText,
                  onChanged: (v) => save(
                    p.copyWith(
                      allowDetailedNotificationText: v,
                      useGenericNotificationText: v
                          ? false
                          : p.useGenericNotificationText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Sharing & family',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Require confirmation before sharing records',
                  ),
                  value: p.requireConfirmationBeforeSharing,
                  onChanged: (v) =>
                      save(p.copyWith(requireConfirmationBeforeSharing: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable family profile access'),
                  value: p.familyProfileAccessEnabled,
                  onChanged: (v) =>
                      save(p.copyWith(familyProfileAccessEnabled: v)),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Data & account',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Your readable data export has been prepared',
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Export my data'),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDelete(context, ref),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete account'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(wellnessProvider).notifications;
    void save(NotificationPreferences v) {
      ref.read(wellnessProvider.notifier).saveNotifications(v);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification preferences updated')),
      );
    }

    return _Page(
      title: 'Notification preferences',
      subtitle: 'Reminder scheduling is simulated in this product demo.',
      child: _Section(
        title: 'Health reminders',
        child: Column(
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Health reminders enabled'),
              value: n.enabled,
              onChanged: (v) => save(n.copyWith(enabled: v)),
            ),
            RadioGroup<bool>(
              groupValue: n.genericText,
              onChanged: (value) {
                if (!n.enabled || value == null) return;
                save(n.copyWith(genericText: value, detailedText: !value));
              },
              child: const Column(
                children: [
                  RadioListTile<bool>(
                    value: true,
                    title: Text('Generic reminder text'),
                    subtitle: Text('You have a health reminder.'),
                  ),
                  RadioListTile<bool>(
                    value: false,
                    title: Text('Detailed reminder text'),
                    subtitle: Text('Off by default for privacy.'),
                  ),
                ],
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Reminder time'),
              subtitle: Text(
                TimeOfDay(hour: n.hour, minute: n.minute).format(context),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: n.enabled
                  ? () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(hour: n.hour, minute: n.minute),
                      );
                      if (time != null) {
                        save(n.copyWith(hour: time.hour, minute: time.minute));
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = ref.watch(wellnessProvider).family;
    return _Page(
      title: 'Family profiles',
      subtitle:
          'Keep basic family information organized without mixing it into your personal timeline.',
      action: IconButton(
        onPressed: () => _familyDialog(context, ref),
        icon: const Icon(Icons.person_add_alt),
        tooltip: 'Add family member',
      ),
      child: Column(
        children: [
          const _Notice(
            icon: Icons.shield_outlined,
            text:
                'Your personal health timeline remains separate from family profiles.',
          ),
          const SizedBox(height: 20),
          if (members.isEmpty)
            const _Empty(
              icon: Icons.family_restroom,
              title: 'No family profiles yet',
              message:
                  'Add someone only if you would like to keep basic family health information organized.',
            )
          else
            for (final member in members)
              SparkleCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(member.name),
                  subtitle: Text('${member.relationship} · ${member.ageRange}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') {
                        _familyDialog(context, ref, member);
                      } else {
                        ref
                            .read(wellnessProvider.notifier)
                            .deleteFamily(member.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ProfileHubScreen extends ConsumerWidget {
  const ProfileHubScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).value;
    final email = ref.watch(authStateProvider).value?.email ?? '';
    return _Page(
      title: 'Profile',
      subtitle: 'Your account and preferences.',
      maxWidth: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SparkleCard(
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  child: Icon(Icons.person_outline),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.nickname ?? 'Your profile',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(email),
                      Text(profile?.lifeStage.label ?? 'General wellness'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('YOUR SETTINGS', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 10),
          for (final item in [
            (
              Icons.badge_outlined,
              'Health profile',
              AppRoutes.editHealthProfile,
            ),
            (Icons.shield_outlined, 'Privacy', AppRoutes.privacy),
            (
              Icons.notifications_none,
              'Notifications',
              AppRoutes.notifications,
            ),
            (Icons.family_restroom_outlined, 'Family', AppRoutes.family),
          ])
            SparkleCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(item.$1),
                title: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => item.$3 == AppRoutes.editHealthProfile
                    ? context.push(item.$3)
                    : context.go(item.$3),
              ),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

extension on TimelineEventType {
  String get label => switch (this) {
    TimelineEventType.symptom => 'Symptom log',
    TimelineEventType.period => 'Period entry',
    TimelineEventType.healthRecord => 'Health record',
    TimelineEventType.aiInsight => 'Sparkle insight',
    TimelineEventType.doctorSummary => 'Doctor visit',
  };
  String get shortLabel => switch (this) {
    TimelineEventType.symptom => 'Symptoms',
    TimelineEventType.period => 'Period',
    TimelineEventType.healthRecord => 'Records',
    TimelineEventType.aiInsight => 'Insights',
    TimelineEventType.doctorSummary => 'Doctor visits',
  };
  IconData get icon => switch (this) {
    TimelineEventType.symptom => Icons.monitor_heart_outlined,
    TimelineEventType.period => Icons.water_drop_outlined,
    TimelineEventType.healthRecord => Icons.folder_copy_outlined,
    TimelineEventType.aiInsight => Icons.auto_awesome,
    TimelineEventType.doctorSummary => Icons.medical_information_outlined,
  };
}

class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    this.maxWidth = 1120,
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? action;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: ConstrainedPage(
      maxWidth: maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (context.canPop()) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(onPressed: context.pop),
            ),
            const SizedBox(height: 8),
          ],
          SparklePageHeader(title: title, subtitle: subtitle, action: action),
          const SizedBox(height: 32),
          child,
        ],
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: SparkleCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          child,
        ],
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(icon),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) =>
      SparkleEmptyState(icon: icon, title: title, message: message);
}

class _LoadingCards extends StatelessWidget {
  const _LoadingCards();
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 3; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 86,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
    ],
  );
}

class _SafeError extends StatelessWidget {
  const _SafeError();
  @override
  Widget build(BuildContext context) => const _Empty(
    icon: Icons.cloud_off_outlined,
    title: 'Something did not load',
    message: 'Your information is safe. Try again when you are ready.',
  );
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.event});
  final TimelineEvent event;
  @override
  Widget build(BuildContext context) {
    final mobile = !context.isTablet;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: mobile ? 38 : 50,
            child: Column(
              children: [
                SparkleIconTile(icon: event.type.icon, size: mobile ? 32 : 36),
                Expanded(
                  child: Container(
                    width: 1,
                    color: Theme.of(context).dividerColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: mobile ? 6 : 10, bottom: 18),
              child: SparkleCard(
                padding: EdgeInsets.all(mobile ? 14 : 18),
                onTap: () {},
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          DateFormat.MMMd().format(event.date),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      event.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightResult extends StatelessWidget {
  const _InsightResult({required this.insight, required this.onSave});
  final InsightEntry insight;
  final VoidCallback onSave;
  @override
  Widget build(BuildContext context) => _Section(
    title: 'Your educational insight',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Plain-language summary',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(insight.summary),
        const SizedBox(height: 16),
        Text(
          'Possible pattern noticed',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(insight.pattern),
        const SizedBox(height: 16),
        Text(
          'Questions you could ask your doctor',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final q in insight.questions) Text('• $q'),
        const SizedBox(height: 16),
        Text(
          'When to seek care',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(insight.careGuidance),
        const SizedBox(height: 16),
        const _Notice(
          icon: Icons.medical_information_outlined,
          text: InsightEntry.disclaimer,
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: onSave, child: const Text('Save to timeline')),
      ],
    ),
  );
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Delete your Sparkle Lite account?'),
      content: const Text(
        'This demo action will remove locally stored Sparkle Lite data from this device.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (ok == true) {
    await ref.read(localStoreProvider).clearSparkleData();
    await ref.read(authRepositoryProvider).signOut();
  }
}

Future<void> _familyDialog(
  BuildContext context,
  WidgetRef ref, [
  FamilyMember? existing,
]) async {
  final name = TextEditingController(text: existing?.name);
  final notes = TextEditingController(text: existing?.notes);
  var relationship = existing?.relationship ?? 'Partner';
  var age = existing?.ageRange ?? '25–34';
  final key = GlobalKey<FormState>();
  await showDialog(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(
          existing == null ? 'Add family member' : 'Edit family member',
        ),
        content: SizedBox(
          width: 420,
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Name / nickname',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Name is required.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: relationship,
                    decoration: const InputDecoration(
                      labelText: 'Relationship',
                    ),
                    items: [
                      for (final v in [
                        'Partner',
                        'Child',
                        'Parent',
                        'Sibling',
                        'Other',
                      ])
                        DropdownMenuItem(value: v, child: Text(v)),
                    ],
                    onChanged: (v) => setState(() => relationship = v!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: age,
                    decoration: const InputDecoration(labelText: 'Age range'),
                    items: [
                      for (final v in [
                        'Under 18',
                        '18–24',
                        '25–34',
                        '35–44',
                        '45–54',
                        '55+',
                      ])
                        DropdownMenuItem(value: v, child: Text(v)),
                    ],
                    onChanged: (v) => setState(() => age = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notes,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Basic notes (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!key.currentState!.validate()) return;
              await ref
                  .read(wellnessProvider.notifier)
                  .saveFamily(
                    FamilyMember(
                      id: existing?.id ?? '',
                      name: name.text.trim(),
                      relationship: relationship,
                      ageRange: age,
                      notes: notes.text.trim(),
                    ),
                  );
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  notes.dispose();
}
