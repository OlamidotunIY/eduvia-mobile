import 'package:eduvia_mobile/core/common/data/countries.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_avatar.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/widgets/marketplace_currency_formatter.dart';
import 'package:flutter/material.dart';

/// Editorial showcase card mirroring `eduvia-web`'s `AcademyCard`.
class MarketplaceAcademyCard extends StatelessWidget {
  const MarketplaceAcademyCard({
    super.key,
    required this.organization,
    required this.onTap,
  });

  final MarketplaceOrganization organization;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final visibleSubjects = organization.subjects.take(3).toList();
    final extraSubjectsCount =
        (organization.subjects.length - visibleSubjects.length).clamp(0, 999);
    final country = organization.country.isNotEmpty
        ? findCountryByCode(organization.country)
        : null;
    final price = organization.startingPrice;

    return Material(
      color: pallet.card,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: pallet.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _CoverArt(
                      coverUrl: organization.coverImageUrl,
                      name: organization.name,
                    ),
                    if (organization.acceptingTeachers)
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: pallet.card.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Hiring tutors',
                            style: textTheme.labelMedium?.copyWith(
                              color: pallet.primary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        EduviaAvatar(
                          name: organization.name,
                          size: EduviaAvatarSize.sm,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            organization.name,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (country != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${country.flagEmoji} ${country.code}',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: pallet.mutedForeground,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      organization.plainDescription,
                      style: textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (visibleSubjects.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final subject in visibleSubjects)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: pallet.muted,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                              ),
                              child: Text(
                                subject.name,
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.foreground,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          if (extraSubjectsCount > 0)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 4,
                              ),
                              child: Text(
                                '+$extraSubjectsCount more',
                                style: textTheme.bodySmall?.copyWith(
                                  color: pallet.mutedForeground,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _MetaStat(
                          icon: Icons.people_outline_rounded,
                          label:
                              '${organization.teacherCount} ${organization.teacherCount == 1 ? 'tutor' : 'tutors'}',
                        ),
                        _MetaStat(
                          icon: Icons.school_outlined,
                          label:
                              '${organization.studentCount} ${organization.studentCount == 1 ? 'student' : 'students'}',
                        ),
                        if (price != null && price.lessonsPerInterval > 0)
                          _MetaStat(
                            icon: Icons.calendar_today_outlined,
                            label:
                                '${price.lessonsPerInterval} lessons/${formatBillingInterval(price.billingInterval)}',
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, color: pallet.border),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        if (price != null)
                          Text.rich(
                            TextSpan(
                              text: 'From ',
                              style: textTheme.bodySmall?.copyWith(
                                color: pallet.mutedForeground,
                              ),
                              children: [
                                TextSpan(
                                  text: formatMinorCurrency(
                                    price.amount,
                                    price.currency,
                                  ),
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      ' / ${formatBillingInterval(price.billingInterval)}',
                                ),
                              ],
                            ),
                          )
                        else
                          Text(
                            'Custom tuition plans',
                            style: textTheme.labelLarge,
                          ),
                        if (organization.activePlansCount > 0)
                          Text(
                            '${organization.activePlansCount} ${organization.activePlansCount == 1 ? 'plan' : 'plans'}',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({required this.coverUrl, required this.name});

  final String? coverUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final url = coverUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _FallbackCover(pallet: pallet),
      );
    }
    return _FallbackCover(pallet: pallet);
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover({required this.pallet});

  final AppPallet pallet;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            pallet.primary.withValues(alpha: 0.16),
            pallet.accent,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.apartment_rounded,
          size: 40,
          color: pallet.primary.withValues(alpha: 0.55),
        ),
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  const _MetaStat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: pallet.mutedForeground),
        const SizedBox(width: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
        ),
      ],
    );
  }
}
