import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/router/paths/more_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Compact identity header at the top of the Tablet Master rail.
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
    final textTheme = Theme.of(context).textTheme;
    final name = user.displayName.isEmpty ? user.email : user.displayName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 10, 14),
      child: Row(
        children: [
          EduviaAvatar(name: name, size: EduviaAvatarSize.md),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (user.emailVerified) ...[
                      const SizedBox(width: 5),
                      Icon(
                        Icons.verified_rounded,
                        size: 15,
                        color: pallet.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: textTheme.bodySmall?.copyWith(
                    color: pallet.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                EduviaBadge(
                  label: user.activeOrganizationRoleName ?? roleLabel,
                  variant: EduviaBadgeVariant.primarySoft,
                  compact: true,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Open General profile',
            onPressed: () => context.push(MorePaths.generalProfile),
            icon: Icon(
              Icons.open_in_new_rounded,
              size: 17,
              color: pallet.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
