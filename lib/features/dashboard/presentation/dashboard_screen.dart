import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sparkle_lite/features/health_records/data/models/health_record.dart';
import 'package:sparkle_lite/features/profile/data/health_profile.dart';
import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/responsive/responsive_layout.dart';
import '../../../core/widgets/constrained_page.dart';
import '../../../core/widgets/sparkle_ui.dart';
import '../../health_records/providers/health_record_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../../symptom_tracker/providers/symptom_providers.dart';
import '../../wellness/providers/wellness_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final logs = ref.watch(symptomLogsProvider).value ?? [];
    final records = ref.watch(healthRecordsProvider).value ?? [];
    final wellness = ref.watch(wellnessProvider);
    return Scaffold(
      body: profile.when(
        loading: () => const _DashboardLoading(),
        error: (_, _) => const Center(
          child: Text('Something did not load. Your information is safe.'),
        ),
        data: (p) {
          final hour = DateTime.now().hour;
          final greeting = hour < 12
              ? 'Good morning'
              : hour < 18
              ? 'Good afternoon'
              : 'Good evening';
          return ConstrainedPage(
            maxWidth: 1280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$greeting, ${p?.nickname ?? 'there'}',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  context.isDesktop
                      ? 'A calm overview of your health journey.'
                      : "Here's your health space today.",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                _HealthHero(
                  lifeStage: p?.lifeStage.label ?? 'General wellness',
                  logs: logs.length,
                  records: records.length,
                  reminder: wellness.notifications.enabled
                      ? 'Tomorrow · ${TimeOfDay(hour: wellness.notifications.hour, minute: wellness.notifications.minute).format(context)}'
                      : 'Not scheduled',
                ),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (context, c) {
                    final main = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Recent activity',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        if (logs.isEmpty && records.isEmpty)
                          const _DashboardEmpty()
                        else ...[
                          for (final log in logs.take(2))
                            SparkleCard(
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.monitor_heart_outlined),
                                ),
                                title: const Text('Health log'),
                                subtitle: Text(
                                  '${DateFormat.yMMMd().format(log.date)} · Pain ${log.painLevel}/10',
                                ),
                                onTap: () =>
                                    context.push(AppRoutes.editSymptom(log.id)),
                              ),
                            ),
                          for (final record in records.take(2))
                            SparkleCard(
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.description_outlined),
                                ),
                                title: Text(record.title),
                                subtitle: Text(
                                  '${record.recordType.label} · ${DateFormat.yMMMd().format(record.recordDate)}',
                                ),
                                onTap: () => context.push(
                                  AppRoutes.healthRecord(record.id),
                                ),
                              ),
                            ),
                        ],
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () => context.go(AppRoutes.timeline),
                          child: const Text('View full timeline'),
                        ),
                      ],
                    );
                    final side = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Quick actions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          children: const [
                            _Action(
                              icon: Icons.add_chart,
                              label: 'Log symptom',
                              subtitle: 'Capture how you feel',
                              tint: AppColors.mintSoft,
                              route: AppRoutes.addSymptom,
                            ),
                            _Action(
                              icon: Icons.upload_file,
                              label: 'Upload record',
                              subtitle: 'Keep documents close',
                              tint: AppColors.lavender,
                              route: AppRoutes.uploadRecord,
                            ),
                            _Action(
                              icon: Icons.auto_awesome,
                              label: 'Ask Sparkle',
                              subtitle: 'Notice useful patterns',
                              tint: AppColors.blush,
                              route: AppRoutes.insights,
                            ),
                            _Action(
                              icon: Icons.medical_information_outlined,
                              label: 'Prepare visit',
                              subtitle: 'Organize your story',
                              tint: AppColors.surfaceContainerHigh,
                              route: AppRoutes.doctorVisit,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SparkleCard(
                          tint: AppColors.lavender,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Latest insight',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                wellness.insights.isEmpty
                                    ? 'Select recent logs to create a supportive educational insight.'
                                    : wellness.insights.first.summary,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Educational insight — not a diagnosis',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                    return context.isDesktop
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 3, child: main),
                              const SizedBox(width: 24),
                              SizedBox(width: 340, child: side),
                            ],
                          )
                        : Column(
                            children: [side, const SizedBox(height: 28), main],
                          );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HealthHero extends StatelessWidget {
  const _HealthHero({
    required this.lifeStage,
    required this.logs,
    required this.records,
    required this.reminder,
  });
  final String lifeStage;
  final int logs, records;
  final String reminder;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(context.isDesktop ? 30 : 24),
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -20,
          top: -34,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .3),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          right: 52,
          bottom: -60,
          child: Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .08),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YOUR HEALTH SPACE',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You’re tracking $lifeStage.',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _HeroStat(
                  icon: Icons.monitor_heart_outlined,
                  label: '$logs recent logs',
                ),
                _HeroStat(
                  icon: Icons.folder_copy_outlined,
                  label: '$records health records',
                ),
                _HeroStat(icon: Icons.notifications_none, label: reminder),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .7),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.darkTeal),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkTeal,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.tint,
    required this.route,
  });
  final IconData icon;
  final String label, subtitle, route;
  final Color tint;
  @override
  Widget build(BuildContext context) => SparkleCard(
    tint: tint,
    padding: const EdgeInsets.all(14),
    onTap: () => context.push(route),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SparkleIconTile(
          icon: icon,
          color: Colors.white.withValues(alpha: .72),
          size: 38,
        ),
        const Spacer(),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _DashboardEmpty extends StatelessWidget {
  const _DashboardEmpty();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.timeline_outlined, size: 42),
          const SizedBox(height: 10),
          Text(
            'Your health space is ready',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Text(
            'New logs, records, and saved summaries will appear here.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();
  @override
  Widget build(BuildContext context) => ConstrainedPage(
    child: Column(
      children: [
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 110,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
      ],
    ),
  );
}
