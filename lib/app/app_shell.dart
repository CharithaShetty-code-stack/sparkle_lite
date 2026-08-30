import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/responsive/responsive_layout.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import 'router.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});
  final Widget child;

  static const _items = [
    (AppRoutes.dashboard, Icons.grid_view_rounded, 'Overview'),
    (AppRoutes.timeline, Icons.timeline_rounded, 'Timeline'),
    (AppRoutes.symptoms, Icons.monitor_heart_outlined, 'Symptoms'),
    (AppRoutes.records, Icons.folder_copy_outlined, 'Health records'),
    (AppRoutes.doctorVisit, Icons.medical_information_outlined, 'Doctor visit'),
    (AppRoutes.family, Icons.family_restroom_outlined, 'Family'),
    (AppRoutes.privacy, Icons.shield_outlined, 'Privacy'),
    (
      AppRoutes.notifications,
      Icons.notifications_none_rounded,
      'Notifications',
    ),
    (AppRoutes.profile, Icons.person_outline_rounded, 'Profile'),
  ];

  int _index(String location) {
    final index = _items.indexWhere(
      (item) => location == item.$1 || location.startsWith('${item.$1}/'),
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selected = _index(location);
    if (context.isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(selected: selected),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    const mobile = [0, 1, 3, 8];
    final mobileSelected = switch (selected) {
      5 || 6 || 7 || 8 => 3,
      1 => 1,
      3 => 2,
      _ => 0,
    };
    final focusedRoute =
        location == AppRoutes.addSymptom ||
        location == AppRoutes.uploadRecord ||
        (location.startsWith('${AppRoutes.symptoms}/') &&
            location != AppRoutes.addSymptom) ||
        (location.startsWith('${AppRoutes.records}/') &&
            location != AppRoutes.uploadRecord);
    return Scaffold(
      body: child,
      bottomNavigationBar: focusedRoute
          ? null
          : DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: NavigationBar(
                selectedIndex: mobileSelected,
                onDestinationSelected: (index) =>
                    context.go(_items[mobile[index]].$1),
                destinations: [
                  for (final i in mobile)
                    NavigationDestination(
                      icon: Icon(_items[i].$2),
                      selectedIcon: Icon(_items[i].$2),
                      label: _items[i].$3,
                    ),
                ],
              ),
            ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({required this.selected});
  final int selected;
  @override
  Widget build(BuildContext context) => Container(
    width: 256,
    color: AppColors.canvasCool,
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.xxl,
      AppSpacing.md,
      AppSpacing.md,
    ),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                _BrandMark(),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sparkle Lite',
                        style: TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.3,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Private health companion',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          const _Category('HEALTH SPACE'),
          for (var i = 0; i < 5; i++)
            _SideItem(index: i, selected: i == selected),
          const SizedBox(height: AppSpacing.lg),
          const _Category('WORKSPACE'),
          for (var i = 5; i < 8; i++)
            _SideItem(index: i, selected: i == selected),
          const Spacer(),
          const _Category('ACCOUNT'),
          _SideItem(index: 8, selected: selected == 8),
        ],
      ),
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(AppRadius.medium),
    ),
    child: const Icon(Icons.spa_outlined, color: AppColors.darkTeal, size: 22),
  );
}

class _Category extends StatelessWidget {
  const _Category(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.sm,
      0,
      AppSpacing.sm,
      AppSpacing.xs,
    ),
    child: Text(label, style: Theme.of(context).textTheme.labelSmall),
  );
}

class _SideItem extends StatelessWidget {
  const _SideItem({required this.index, required this.selected});
  final int index;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final item = AppShell._items[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            minTileHeight: 46,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            hoverColor: AppColors.mintSoft,
            leading: Icon(
              item.$2,
              size: 21,
              color: selected ? AppColors.darkTeal : AppColors.onSurfaceVariant,
            ),
            title: Text(
              item.$3,
              style: TextStyle(
                fontSize: 14,
                color: selected
                    ? AppColors.darkTeal
                    : AppColors.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            onTap: () => context.go(item.$1),
          ),
        ),
      ),
    );
  }
}
