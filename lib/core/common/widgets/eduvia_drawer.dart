/// Purpose: Unified responsive side drawer overlay with blurred backdrop.
/// Responsibilities: Spans 100% width on phones (with explicit close button) and wider width on tablets (`min(620, 55% width)`).
/// Non-responsibilities: Does not own the drawer's business content or state.
/// Collaborators: BoardSidePanelHost, LessonGuide drawer, app-wide drawers.
import 'dart:math' as math;
import 'dart:ui';

import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class EduviaDrawerOverlay extends StatelessWidget {
  const EduviaDrawerOverlay({
    super.key,
    required this.onDismiss,
    required this.child,
    this.title,
    this.maxTabletWidth = 620,
    this.tabletWidthFactor = 0.56,
    this.showHeader = false,
  });

  final VoidCallback onDismiss;
  final Widget child;
  final String? title;
  final double maxTabletWidth;
  final double tabletWidthFactor;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final isPhone = maxW < 600;
        final drawerWidth = isPhone
            ? maxW
            : math.min(maxTabletWidth, math.max(460.0, maxW * tabletWidthFactor));

        return Stack(
          children: [
            if (!isPhone)
              Positioned.fill(
                child: GestureDetector(
                  onTap: onDismiss,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: Container(
                      color: pallet.foreground.withValues(alpha: 0.24),
                    ),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: Material(
                elevation: 18,
                color: pallet.background,
                child: Container(
                  width: drawerWidth,
                  height: double.infinity,
                  decoration: isPhone
                      ? null
                      : BoxDecoration(
                          border: Border(
                            left: BorderSide(color: pallet.border),
                          ),
                        ),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showHeader)
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 12, 10, 12),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: pallet.border),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title ?? '',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close',
                                  onPressed: onDismiss,
                                  icon: const Icon(LucideIcons.x, size: 18),
                                ),
                              ],
                            ),
                          ),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
