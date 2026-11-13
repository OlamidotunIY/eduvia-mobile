import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Flexible, reusable top application header for tab screens and detail pages.
///
/// Supports either a standard [title] + optional [eyebrow] / [subtitle], or a
/// custom [leading] widget (such as [EduviaProfileHeaderContent] on Home),
/// optional back button, trailing [actions], and a flush pinned [bottom] strip
/// (such as [EduviaTabBar]).
class EduviaHeader extends StatelessWidget {
  const EduviaHeader({
    super.key,
    this.title,
    this.subtitle,
    this.eyebrow,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.showBackButton = false,
    this.onBackPressed,
    this.showBottomBorder = true,
    this.backgroundColor,
  });

  final String? title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showBottomBorder;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final hasHeaderBorder = showBottomBorder && bottom == null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? pallet.background,
        border: hasHeaderBorder
            ? Border(
                bottom: BorderSide(color: pallet.border.withValues(alpha: 0.7)),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                showBackButton ? 10 : 20,
                12,
                16,
                bottom == null ? 14 : 6,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showBackButton) ...[
                    EduviaHeaderIconAction(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back',
                      onPressed:
                          onBackPressed ??
                          () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child:
                        leading ??
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (eyebrow != null && eyebrow!.isNotEmpty) ...[
                              Text(
                                eyebrow!.toUpperCase(),
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  letterSpacing: 1.4,
                                  color: pallet.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                            ],
                            if (title != null)
                              Text(
                                title!,
                                style: showBackButton
                                    ? textTheme.titleLarge
                                    : textTheme.headlineMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.mutedForeground,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < actions.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          actions[i],
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// Profile leading block designed for top-level tab headers (e.g. Home).
class EduviaProfileHeaderContent extends StatelessWidget {
  const EduviaProfileHeaderContent({
    super.key,
    required this.name,
    required this.subtitle,
    this.greeting,
    this.onTap,
  });

  final String name;
  final String subtitle;
  final String? greeting;
  final VoidCallback? onTap;

  String _defaultGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: pallet.primary.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: EduviaAvatar(name: name, size: EduviaAvatarSize.md),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    greeting ?? _defaultGreeting(),
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.primary,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name,
                    style: textTheme.titleLarge?.copyWith(height: 1.15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular soft-surface icon button for [EduviaHeader] with optional unread
/// indicator dot or numeric badge.
class EduviaHeaderIconAction extends StatelessWidget {
  const EduviaHeaderIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showDot = false,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool showDot;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: AppPallet.transparent,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Ink(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.72),
              shape: BoxShape.circle,
              border: Border.all(
                color: pallet.border.withValues(alpha: 0.8),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 19, color: pallet.foreground),
                if (badgeCount > 0 || showDot)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: badgeCount > 0 ? 15 : 8,
                      height: badgeCount > 0 ? 15 : 8,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: pallet.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: pallet.background, width: 1.5),
                      ),
                      child: badgeCount > 0
                          ? Text(
                              badgeCount > 9 ? '9+' : '$badgeCount',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: pallet.primaryForeground,
                                height: 1,
                              ),
                            )
                          : null,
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
