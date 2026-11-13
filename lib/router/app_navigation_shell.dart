import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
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
    final thirdLabel = role == UserRole.parent ? 'Reports' : 'Assessments';

    return [
      const _ShellNavItem(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: 'Home',
      ),
      _ShellNavItem(
        icon: secondIcon,
        selectedIcon: secondSelectedIcon,
        label: secondLabel,
      ),
      _ShellNavItem(
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment_rounded,
        label: thirdLabel,
      ),
      const _ShellNavItem(
        icon: Icons.trending_up_rounded,
        selectedIcon: Icons.insights_rounded,
        label: 'Progress',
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

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: pallet.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: pallet.border.withValues(alpha: 0.85)),
              boxShadow: [
                BoxShadow(
                  color: pallet.foreground.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  for (var index = 0; index < items.length; index++)
                    Expanded(
                      child: _FloatingNavTab(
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

class _FloatingNavTab extends StatelessWidget {
  const _FloatingNavTab({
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

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: AppPallet.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? pallet.primary.withValues(alpha: 0.12)
                  : AppPallet.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 21,
                  color: color,
                ),
                const SizedBox(height: 3),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
