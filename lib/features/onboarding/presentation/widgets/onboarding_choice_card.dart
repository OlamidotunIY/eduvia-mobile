import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';

/// Selectable option card mirroring web's `rounded-xl border bg-card p-6` cards
/// on Role Selection and Organization Choice screens.
class OnboardingChoiceCard extends StatelessWidget {
  const OnboardingChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.isHighlighted = false,
    this.isLoading = false,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;
  final bool isHighlighted;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Material(
        color: isHighlighted
            ? pallet.primary.withValues(alpha: 0.05)
            : pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: isHighlighted ? pallet.primary : pallet.border,
                width: isHighlighted ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: pallet.accent,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(icon, size: 26, color: pallet.primary),
                    ),
                    if (isLoading)
                      RepaintBoundary(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: pallet.primary,
                          ),
                        ),
                      )
                    else if (isHighlighted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: pallet.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Recommended',
                          style: textTheme.labelMedium?.copyWith(
                            color: pallet.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    color: pallet.foreground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(description, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
