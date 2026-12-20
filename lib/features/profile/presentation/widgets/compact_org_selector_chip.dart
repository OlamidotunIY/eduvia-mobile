import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/home/presentation/widgets/home_header_bar.dart';
import 'package:flutter/material.dart';

/// Compact organization switcher chip pinned below the mode pill on Tablet.
class CompactOrgSelectorChip extends StatelessWidget {
  const CompactOrgSelectorChip({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final orgName = user.activeOrganizationName;

    return InkWell(
      onTap: () => showOrganizationSwitcherSheet(context, user),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: pallet.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.apartment_rounded, size: 16, color: pallet.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                (orgName != null && orgName.isNotEmpty)
                    ? orgName
                    : '${user.organizations.length} organization(s)',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.unfold_more_rounded,
              size: 16,
              color: pallet.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}
