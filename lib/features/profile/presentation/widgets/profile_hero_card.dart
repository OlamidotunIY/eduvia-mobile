import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Centered identity hero card for [ProfilePage] featuring a large standalone
/// avatar above the name + role badge line and email underneath.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.user,
    required this.roleLabel,
    this.onEditTap,
  });

  final User user;
  final String roleLabel;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final name = user.displayName.isEmpty ? user.email : user.displayName;
    final effectiveRole = user.activeOrganizationRoleName ?? roleLabel;

    return EduviaCard(
      onTap: onEditTap,
      padding: density.compactMode
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      radius: 20,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: pallet.primary.withValues(alpha: 0.28),
                  width: 2.5,
                ),
              ),
              child: EduviaAvatar(name: name, size: EduviaAvatarSize.xl),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.emailVerified) ...[
                      const SizedBox(width: 5),
                      Icon(
                        Icons.verified_rounded,
                        size: 18,
                        color: pallet.primary,
                      ),
                    ],
                  ],
                ),
                EduviaBadge(
                  label: effectiveRole,
                  variant: EduviaBadgeVariant.primarySoft,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              user.email,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: pallet.mutedForeground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
