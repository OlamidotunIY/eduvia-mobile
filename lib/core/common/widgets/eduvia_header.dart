import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Open, canvas-blended top header for tab screens and pushed detail pages.
///
/// Sits directly on [pallet.background] with generous editorial breathing room
/// and no heavy horizontal divider line unless [showBottomBorder] is opted in.
class EduviaHeader extends StatelessWidget {
  const EduviaHeader({
    super.key,
    this.title,
    this.subtitle,
    this.eyebrow,
    this.leading,
    this.leadingAction,
    this.actions = const [],
    this.bottom,
    this.showBackButton = false,
    this.onBackPressed,
    this.showBottomBorder = false,
    this.backgroundColor,
  });

  final String? title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? leading;
  final Widget? leadingAction;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final bool showBottomBorder;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final hasHeaderBorder =
        (showBottomBorder || density.highContrast) && bottom == null;
    final bgColor = backgroundColor ?? pallet.background;
    final bgBrightness = ThemeData.estimateBrightnessForColor(bgColor);
    final overlayStyle = (bgBrightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: bgBrightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
          statusBarBrightness: bgBrightness,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          border: hasHeaderBorder
              ? Border(
                  bottom: BorderSide(
                    width: density.borderWidth,
                    color: density.highContrast
                        ? pallet.border
                        : pallet.border.withValues(alpha: 0.55),
                  ),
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
                  (showBackButton || leadingAction != null) ? 12 : 20,
                  density.headerVerticalPadding,
                  16,
                  bottom == null ? density.headerVerticalPadding - 2 : 8,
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
                    ] else if (leadingAction != null) ...[
                      leadingAction!,
                      const SizedBox(width: 10),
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
                                  letterSpacing: 1.5,
                                  color: pallet.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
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
                              const SizedBox(height: 3),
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
      ),
    );
  }
}

/// Profile + workspace leading block designed for top-level tab headers (Home).
class EduviaProfileHeaderContent extends StatelessWidget {
  const EduviaProfileHeaderContent({
    super.key,
    required this.name,
    required this.subtitle,
    this.subtitleWidget,
    this.greeting,
    this.onTap,
  });

  final String name;
  final String subtitle;
  final Widget? subtitleWidget;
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

    return Row(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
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
                  height: 1.15,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 1),
              Text(
                name,
                style: textTheme.titleLarge?.copyWith(height: 1.2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              subtitleWidget ??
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
    );
  }
}

/// Soft borderless circular icon button (`44x44` touch target) for [EduviaHeader]
/// with optional unread indicator dot or numeric badge.
class EduviaHeaderIconAction extends StatelessWidget {
  const EduviaHeaderIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showDot = false,
    this.badgeCount = 0,
    this.transparentBackground = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool showDot;
  final int badgeCount;
  final bool transparentBackground;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;

    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: transparentBackground ? AppPallet.transparent : pallet.muted,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 20, color: pallet.foreground),
                  if (badgeCount > 0 || showDot)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        width: badgeCount > 0 ? 17 : 8,
                        height: badgeCount > 0 ? 17 : 8,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: pallet.primary,
                          shape: BoxShape.circle,
                        ),
                        child: badgeCount > 0
                            ? Text(
                                badgeCount > 9 ? '9+' : '$badgeCount',
                                style: TextStyle(
                                  fontSize: 9,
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
