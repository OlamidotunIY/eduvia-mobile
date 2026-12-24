import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/router/paths/command_center_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class _ShellNavItem {
  const _ShellNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  AppWorkspaceMode _watchMode(BuildContext context, User? user) {
    if (user == null || user.isParent) return AppWorkspaceMode.marketplace;
    try {
      return context.watch<AppWorkspaceModeCubit>().effectiveModeFor(user);
    } on Object {
      return AppWorkspaceModeCubit.hasActiveOrganization(user) ||
              (user.isStudent || user.isAdmin)
          ? AppWorkspaceMode.dashboard
          : AppWorkspaceMode.marketplace;
    }
  }

  List<_ShellNavItem> _itemsForMode(UserRole role, AppWorkspaceMode mode) {
    if (mode == AppWorkspaceMode.marketplace) {
      return [
        const _ShellNavItem(
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront_rounded,
          label: 'Home',
        ),
        _ShellNavItem(
          icon: role == UserRole.parent
              ? Icons.family_restroom_outlined
              : Icons.assignment_turned_in_outlined,
          selectedIcon: role == UserRole.parent
              ? Icons.family_restroom_rounded
              : Icons.assignment_turned_in_rounded,
          label: role == UserRole.parent ? 'Children' : 'Applications',
        ),
        const _ShellNavItem(
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
          label: 'Messages',
        ),
        const _ShellNavItem(
          icon: Icons.notifications_outlined,
          selectedIcon: Icons.notifications_rounded,
          label: 'Notifications',
        ),
        const _ShellNavItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: 'Account',
        ),
      ];
    }

    const firstLabel = 'Home';
    const firstIcon = Icons.home_outlined;
    const firstSelectedIcon = Icons.home_rounded;

    final secondLabel = switch (role) {
      UserRole.student => 'Learning',
      UserRole.parent => 'Children',
      _ => 'Classrooms',
    };
    final secondIcon = switch (role) {
      UserRole.student => Icons.menu_book_outlined,
      UserRole.parent => Icons.family_restroom_outlined,
      _ => Icons.school_outlined,
    };
    final secondSelectedIcon = switch (role) {
      UserRole.student => Icons.menu_book_rounded,
      UserRole.parent => Icons.family_restroom_rounded,
      _ => Icons.school_rounded,
    };

    final fourthLabel = role == UserRole.parent ? 'Reports' : 'Calendar';
    final fourthIcon = role == UserRole.parent
        ? Icons.assessment_outlined
        : Icons.calendar_month_outlined;
    final fourthSelectedIcon = role == UserRole.parent
        ? Icons.assessment_rounded
        : Icons.calendar_month_rounded;

    return [
      _ShellNavItem(
        icon: firstIcon,
        selectedIcon: firstSelectedIcon,
        label: firstLabel,
      ),
      _ShellNavItem(
        icon: secondIcon,
        selectedIcon: secondSelectedIcon,
        label: secondLabel,
      ),
      const _ShellNavItem(
        icon: Icons.chat_bubble_outline_rounded,
        selectedIcon: Icons.chat_bubble_rounded,
        label: 'Messages',
      ),
      _ShellNavItem(
        icon: fourthIcon,
        selectedIcon: fourthSelectedIcon,
        label: fourthLabel,
      ),
      const _ShellNavItem(
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view_rounded,
        label: 'More',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;
    final role = user?.role ?? UserRole.pending;
    final mode = _watchMode(context, user);
    final items = _itemsForMode(role, mode);
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final selectedIndex = navigationShell.currentIndex;
    final useSidebar = !context.isCompact;
    final canUseAi =
        mode == AppWorkspaceMode.dashboard &&
        user != null &&
        AppWorkspaceModeCubit.hasActiveOrganization(user) &&
        context.watchCanView(AppFeature.aiCommandCenter);

    if (useSidebar) {
      return Scaffold(
        body: Row(
          children: [
            _TabletSidebar(
              items: items,
              selectedIndex: selectedIndex,
              pallet: pallet,
              showAiButton: canUseAi,
              onAiPressed: () => context.push(CommandCenterPaths.commandCenter),
              onSelect: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == selectedIndex,
              ),
            ),
            Container(
              width: density.borderWidth,
              color: density.highContrast
                  ? pallet.border
                  : pallet.border.withValues(alpha: 0.6),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: ColoredBox(
        color: pallet.card,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: density.bottomNavHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  for (var index = 0; index < items.length; index++)
                    Expanded(
                      child: _DockNavTab(
                        item: items[index],
                        selected: selectedIndex == index,
                        pallet: pallet,
                        textTheme: textTheme,
                        onTap: () {
                          navigationShell.goBranch(
                            index,
                            initialLocation: index == selectedIndex,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-height, logo-free, icon-only tablet sidebar with a top-separated AI
/// action trigger (square, 10px radius, subtle background tint, no active state)
/// and soft translucent primary active indicators for the 5 navigation tabs.
class _TabletSidebar extends StatelessWidget {
  const _TabletSidebar({
    required this.items,
    required this.selectedIndex,
    required this.pallet,
    required this.showAiButton,
    required this.onAiPressed,
    required this.onSelect,
  });

  final List<_ShellNavItem> items;
  final int selectedIndex;
  final AppPallet pallet;
  final bool showAiButton;
  final VoidCallback onAiPressed;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return ColoredBox(
      color: pallet.card,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 80,
          height: double.infinity,
          child: Column(
            children: [
              if (showAiButton)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: _SidebarAiButton(
                    pallet: pallet,
                    onTap: onAiPressed,
                  ),
                ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      if (index > 0) const SizedBox(height: 12),
                      _SidebarIconButton(
                        item: items[index],
                        selected: selectedIndex == index,
                        pallet: pallet,
                        duration: duration,
                        onTap: () => onSelect(index),
                      ),
                    ],
                  ],
                ),
              ),
              if (showAiButton) const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact square AI trigger pinned to the top of [_TabletSidebar].
/// Intentionally has no active state, uses a 10px border radius, and takes a
/// subtle shade of the app background color so it feels distinct without loud
/// contrast against the rail.
class _SidebarAiButton extends StatelessWidget {
  const _SidebarAiButton({
    required this.pallet,
    required this.onTap,
  });

  final AppPallet pallet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(10);

    return Semantics(
      button: true,
      label: 'AI Command Center',
      child: Tooltip(
        message: 'AI Command Center',
        child: Material(
          color: pallet.background,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: pallet.border.withValues(alpha: 0.55),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 20,
                color: pallet.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarIconButton extends StatelessWidget {
  const _SidebarIconButton({
    required this.item,
    required this.selected,
    required this.pallet,
    required this.duration,
    required this.onTap,
  });

  final _ShellNavItem item;
  final bool selected;
  final AppPallet pallet;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBackground = pallet.primary.withValues(
      alpha: isDark ? 0.18 : 0.12,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: Material(
          color: AppPallet.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: duration,
              curve: EduviaMotion.easeOut,
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? activeBackground : AppPallet.transparent,
              ),
              child: Icon(
                selected ? item.selectedIcon : item.icon,
                size: 26,
                color: selected ? pallet.primary : pallet.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockNavTab extends StatelessWidget {
  const _DockNavTab({
    required this.item,
    required this.selected,
    required this.pallet,
    required this.textTheme,
    required this.onTap,
  });

  final _ShellNavItem item;
  final bool selected;
  final AppPallet pallet;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? pallet.primary : pallet.mutedForeground;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: duration,
              curve: EduviaMotion.easeOut,
              width: selected ? 26 : 0,
              height: 3,
              margin: const EdgeInsets.only(bottom: 7),
              decoration: BoxDecoration(
                color: selected ? pallet.primary : AppPallet.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Icon(
              selected ? item.selectedIcon : item.icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
