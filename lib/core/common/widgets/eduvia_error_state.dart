import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Semantic classification for recoverable failure states so users see calm,
/// plain-language recovery guidance rather than raw error dumps.
enum EduviaErrorKind { network, unauthorized, forbidden, notFound, server }

/// Borderless, calm full-panel recoverable error state for pages and content regions.
class EduviaErrorState extends StatefulWidget {
  const EduviaErrorState({
    super.key,
    required this.message,
    this.title,
    this.kind,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.secondaryLabel,
    this.onSecondaryAction,
    this.compact = false,
  });

  final String message;
  final String? title;
  final EduviaErrorKind? kind;
  final VoidCallback? onRetry;
  final String retryLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryAction;
  final bool compact;

  static EduviaErrorKind inferKind(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('socket') ||
        lower.contains('network') ||
        lower.contains('connection') ||
        lower.contains('timed out') ||
        lower.contains('timeout') ||
        lower.contains('offline') ||
        lower.contains('failed host lookup')) {
      return EduviaErrorKind.network;
    }
    if (lower.contains('401') ||
        lower.contains('unauthorized') ||
        lower.contains('session expired') ||
        lower.contains('token')) {
      return EduviaErrorKind.unauthorized;
    }
    if (lower.contains('403') ||
        lower.contains('forbidden') ||
        lower.contains('permission')) {
      return EduviaErrorKind.forbidden;
    }
    if (lower.contains('404') || lower.contains('not found')) {
      return EduviaErrorKind.notFound;
    }
    return EduviaErrorKind.server;
  }

  @override
  State<EduviaErrorState> createState() => _EduviaErrorStateState();
}

class _EduviaErrorStateState extends State<EduviaErrorState> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final resolvedKind =
        widget.kind ?? EduviaErrorState.inferKind(widget.message);

    final (
      icon,
      defaultTitle,
      guidance,
      accentBg,
      accentFg,
    ) = switch (resolvedKind) {
      EduviaErrorKind.network => (
        Icons.wifi_off_rounded,
        'Connection interrupted',
        'Could not reach Eduvia servers. Check your internet connection and retry.',
        pallet.warningSoft,
        pallet.warningForeground,
      ),
      EduviaErrorKind.unauthorized => (
        Icons.lock_clock_outlined,
        'Session needs refresh',
        'Your sign-in session may have expired. Retry or sign in again to continue.',
        pallet.warningSoft,
        pallet.warningForeground,
      ),
      EduviaErrorKind.forbidden => (
        Icons.shield_outlined,
        'Access restricted',
        'Your current account role cannot view this resource.',
        pallet.destructiveSoft,
        pallet.destructiveForeground,
      ),
      EduviaErrorKind.notFound => (
        Icons.search_off_rounded,
        'Content unavailable',
        'This item may have been removed or moved in your organization.',
        pallet.muted,
        pallet.mutedForeground,
      ),
      EduviaErrorKind.server => (
        Icons.cloud_off_outlined,
        'Unable to load this view',
        'Something went wrong while loading data. Please try again in a moment.',
        pallet.destructiveSoft,
        pallet.destructiveForeground,
      ),
    };

    final rawTrimmed = widget.message.trim();
    final showTechnicalDrawer =
        rawTrimmed.isNotEmpty &&
        rawTrimmed.toLowerCase() != guidance.toLowerCase();

    return Semantics(
      liveRegion: true,
      container: true,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EduviaCard(
            borderless: true,
            radius: widget.compact ? 20 : 24,
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 22 : 28,
              vertical: widget.compact ? 24 : 32,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: widget.compact ? 50 : 60,
                    height: widget.compact ? 50 : 60,
                    decoration: BoxDecoration(
                      color: accentBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: widget.compact ? 23 : 27,
                      color: accentFg,
                    ),
                  ),
                  SizedBox(height: widget.compact ? 14 : 18),
                  Text(
                    widget.title ?? defaultTitle,
                    style: widget.compact
                        ? textTheme.titleMedium
                        : textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    guidance,
                    style: textTheme.bodyMedium?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (showTechnicalDrawer) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => setState(() => _showDetails = !_showDetails),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _showDetails
                                  ? 'Hide technical details'
                                  : 'View technical details',
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _showDetails
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 16,
                              color: pallet.mutedForeground,
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 180),
                      crossFadeState: _showDetails
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: pallet.muted,
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: SelectableText(
                          rawTrimmed,
                          style: textTheme.bodySmall?.copyWith(
                            color: pallet.foreground,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (widget.onRetry != null ||
                      (widget.secondaryLabel != null &&
                          widget.onSecondaryAction != null)) ...[
                    SizedBox(height: widget.compact ? 18 : 22),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (widget.secondaryLabel != null &&
                            widget.onSecondaryAction != null)
                          EduviaButton(
                            label: widget.secondaryLabel!,
                            variant: EduviaButtonVariant.secondary,
                            size: EduviaButtonSize.sm,
                            fullWidth: false,
                            onPressed: widget.onSecondaryAction,
                          ),
                        if (widget.onRetry != null)
                          EduviaButton(
                            label: widget.retryLabel,
                            icon: Icons.refresh_rounded,
                            size: EduviaButtonSize.sm,
                            fullWidth: false,
                            onPressed: widget.onRetry,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
