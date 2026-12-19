import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';

/// Top identity hero card for [ProfilePage] showing avatar, display name,
/// email verification, role badge, and edit action.
class ProfileHeroCard extends StatelessWidget {
  const ProfileHeroCard({
    super.key,
    required this.user,
    required this.roleLabel,
    required this.onEditTap,
  });

  final User user;
  final String roleLabel;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final name = user.displayName.isEmpty ? user.email : user.displayName;

    return EduviaCard(
      padding: const EdgeInsets.all(20),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: pallet.primary.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
                child: EduviaAvatar(name: name, size: EduviaAvatarSize.lg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: textTheme.headlineSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (user.emailVerified) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: pallet.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      style: textTheme.bodyMedium?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: onEditTap,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: pallet.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              EduviaBadge(
                label: user.activeOrganizationRoleName ?? roleLabel,
                variant: EduviaBadgeVariant.primarySoft,
              ),
              if (user.activeOrganizationName != null &&
                  user.activeOrganizationName!.isNotEmpty)
                EduviaBadge(
                  label: user.activeOrganizationName!,
                  variant: EduviaBadgeVariant.secondary,
                ),
              EduviaBadge(
                label: user.timezone.isNotEmpty ? user.timezone : 'UTC',
                variant: EduviaBadgeVariant.outline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
