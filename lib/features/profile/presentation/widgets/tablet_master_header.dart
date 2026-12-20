import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Centered identity header at the top of the Tablet Master rail.
class TabletMasterHeader extends StatelessWidget {
  const TabletMasterHeader({
    super.key,
    required this.user,
    required this.roleLabel,
  });

  final User user;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;
    final name = user.displayName.isEmpty ? user.email : user.displayName;
    final effectiveRole = user.activeOrganizationRoleName ?? roleLabel;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        density.compactMode ? 14 : 16,
        density.compactMode ? 16 : 22,
        density.compactMode ? 14 : 16,
        density.compactMode ? 14 : 18,
      ),
      child: Column(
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
            child: EduviaAvatar(
              name: name,
              size: EduviaAvatarSize.xl,
            ),
          ),
          SizedBox(height: density.compactMode ? 10 : 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                name,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              EduviaBadge(
                label: effectiveRole,
                icon: user.emailVerified ? Icons.verified_rounded : null,
                variant: EduviaBadgeVariant.primarySoft,
                compact: true,
              ),
            ],
          ),
          SizedBox(height: density.compactMode ? 3 : 5),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: pallet.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
