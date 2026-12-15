import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Role selector cards for sign-up (`teacher` vs `parent`) matching `eduvia-web`.
class AuthRoleSelector extends StatelessWidget {
  const AuthRoleSelector({
    super.key,
    required this.selectedRole,
    required this.onChanged,
    this.enabled = true,
  });

  final String selectedRole;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your role', style: textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RoleOptionCard(
                icon: Icons.apartment_rounded,
                title: 'Teacher / Academy',
                description: 'Teach live classes or launch your academy.',
                selected: selectedRole == 'teacher',
                enabled: enabled,
                onTap: () => onChanged('teacher'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RoleOptionCard(
                icon: Icons.people_outline_rounded,
                title: 'Parent / Guardian',
                description: 'Enroll children and monitor progress.',
                selected: selectedRole == 'parent',
                enabled: enabled,
                onTap: () => onChanged('parent'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? pallet.primary.withValues(alpha: 0.08)
              : pallet.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? pallet.primary : pallet.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? pallet.primary : pallet.mutedForeground,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: pallet.foreground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
