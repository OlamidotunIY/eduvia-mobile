import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

enum EduviaAvatarSize { sm, md, lg, xl }

/// Reusable circular initials avatar for headers, learner lists, and profiles.
class EduviaAvatar extends StatelessWidget {
  const EduviaAvatar({
    super.key,
    required this.name,
    this.size = EduviaAvatarSize.md,
    this.highlighted = true,
  });

  final String name;
  final EduviaAvatarSize size;
  final bool highlighted;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    final radius = switch (size) {
      EduviaAvatarSize.sm => 16.0,
      EduviaAvatarSize.md => 19.0,
      EduviaAvatarSize.lg => 24.0,
      EduviaAvatarSize.xl => 44.0,
    };
    final fontSize = switch (size) {
      EduviaAvatarSize.sm => 11.0,
      EduviaAvatarSize.md => 13.0,
      EduviaAvatarSize.lg => 16.0,
      EduviaAvatarSize.xl => 28.0,
    };

    return CircleAvatar(
      radius: radius,
      backgroundColor: highlighted
          ? pallet.primary.withValues(alpha: 0.14)
          : pallet.muted,
      child: Text(
        _initials,
        style: textTheme.labelMedium?.copyWith(
          fontSize: fontSize,
          color: highlighted ? pallet.primary : pallet.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
