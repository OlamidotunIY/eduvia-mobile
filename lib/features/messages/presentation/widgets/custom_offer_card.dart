/// Purpose:
///   Inline chat card displaying a Custom Tuition/Enrollment Offer inside a
///   Mobile messaging conversation, mirroring Web's `CustomOfferCard`.
///
/// Responsibilities:
///   - Show offer title, classroom, cadence, price (or waived), and status pill.
///   - Render Accept / Decline buttons when pending and caller is the recipient parent.
///
/// Non-responsibilities:
///   - Does not execute network mutations directly (delegates to callbacks).
library;

import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CustomOfferItem {
  const CustomOfferItem({
    required this.id,
    required this.title,
    required this.currency,
    required this.priceAmount,
    required this.billingInterval,
    required this.lessonsPerWeek,
    required this.isWaived,
    required this.status,
    required this.parentUserId,
    this.classroomName,
    this.description,
  });

  final String id;
  final String title;
  final String currency;
  final int priceAmount;
  final String billingInterval;
  final int lessonsPerWeek;
  final bool isWaived;
  final String status;
  final String parentUserId;
  final String? classroomName;
  final String? description;

  factory CustomOfferItem.fromJson(Map<String, dynamic> json) {
    return CustomOfferItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Custom offer').toString(),
      currency: (json['currency'] ?? '').toString(),
      priceAmount: (json['priceAmount'] is num)
          ? (json['priceAmount'] as num).round()
          : 0,
      billingInterval: (json['billingInterval'] ?? 'monthly').toString(),
      lessonsPerWeek: (json['lessonsPerWeek'] is num)
          ? (json['lessonsPerWeek'] as num).round()
          : 1,
      isWaived: json['isWaived'] == true,
      status: (json['status'] ?? 'pending').toString(),
      parentUserId: (json['parentUserId'] ?? '').toString(),
      classroomName: json['classroomName']?.toString(),
      description: json['description']?.toString(),
    );
  }
}

class CustomOfferCard extends StatelessWidget {
  const CustomOfferCard({
    super.key,
    required this.offer,
    required this.isParentRecipient,
    this.busy = false,
    this.onAccept,
    this.onDecline,
  });

  final CustomOfferItem offer;
  final bool isParentRecipient;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final priceLabel = offer.isWaived
        ? 'Waived (\$0)'
        : '${offer.currency} ${(offer.priceAmount / 100).toStringAsFixed(2)} / ${offer.billingInterval}';
    final statusColor = switch (offer.status) {
      'accepted' => const Color(0xFF10B981),
      'declined' || 'cancelled' => pallet.destructive,
      _ => pallet.primary,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pallet.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: pallet.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: pallet.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  LucideIcons.fileText,
                  size: 16,
                  color: pallet.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${offer.classroomName ?? 'Classroom'} · ${offer.lessonsPerWeek}x/wk',
                      style: textTheme.labelSmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  offer.status.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          if (offer.description != null && offer.description!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              offer.description!,
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, color: pallet.border),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  priceLabel,
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (offer.status == 'pending' && isParentRecipient) ...[
                EduviaButton(
                  label: 'Decline',
                  size: EduviaButtonSize.sm,
                  variant: EduviaButtonVariant.outline,
                  fullWidth: false,
                  onPressed: busy ? null : onDecline,
                ),
                const SizedBox(width: 8),
                EduviaButton(
                  label: 'Accept',
                  size: EduviaButtonSize.sm,
                  fullWidth: false,
                  onPressed: busy ? null : onAccept,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
