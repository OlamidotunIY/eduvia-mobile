import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_pressable.dart';
import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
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

  List<_ShellNavItem> _itemsForRole(UserRole role) {
    final isTeacherOrAdmin =
        role == UserRole.teacher || role == UserRole.admin;
    final firstLabel = isTeacherOrAdmin ? 'Command' : 'Home';
    final firstIcon = isTeacherOrAdmin
        ? Icons.auto_awesome_outlined
        : Icons.home_outlined;
    final firstSelectedIcon = isTeacherOrAdmin
        ? Icons.auto_awesome_rounded
        : Icons.home_rounded;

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
    final role = userState is AppUserAuthenticated
        ? userState.user.role
        : UserRole.pending;
    final items = _itemsForRole(role);
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final selectedIndex = navigationShell.currentIndex;
    final useRail = !context.isCompact; // >= 600dp (portrait & landscape tablets)
    final isExtendedRail = context.screenWidth >= AppBreakpoints.largeTabletMin;

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              extended: isExtendedRail,
              minWidth: 72,
              minExtendedWidth: 210,
              onDestinationSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == selectedIndex,
              ),
              backgroundColor: pallet.card,
              indicatorColor: pallet.primary.withValues(alpha: 0.14),
              labelType: isExtendedRail
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  isExtendedRail ? 14 : 0,
                  14,
                  isExtendedRail ? 14 : 0,
                  18,
                ),
                child: isExtendedRail
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppLogo(size: 30),
                          const SizedBox(width: 10),
                          Text(
                            'Eduvia',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: pallet.foreground,
                            ),
                          ),
                        ],
                      )
                    : const AppLogo(size: 32),
              ),
              selectedIconTheme: IconThemeData(color: pallet.primary),
              unselectedIconTheme: IconThemeData(color: pallet.mutedForeground),
              selectedLabelTextStyle: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: pallet.primary,
              ),
              unselectedLabelTextStyle: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: pallet.mutedForeground,
              ),
              destinations: [
                for (final item in items)
                  NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
              ],
            ),
            Container(width: 1, color: pallet.surfaceSubtle),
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
            height: 64,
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
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11,
                height: 1.05,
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
