import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/navigation/pending_deep_link_coordinator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/invitations/data/datasources/invitations_remote_data_source.dart';
import 'package:flutter/material.dart';

class ResolvedMobileInviteContext {
  const ResolvedMobileInviteContext({
    required this.kind,
    required this.token,
    required this.role,
    required this.orgName,
    this.inviteeEmailMasked,
    this.inviterName,
  });

  final String kind; // 'organization' | 'parent'
  final String token;
  final String role; // 'teacher' | 'parent'
  final String orgName;
  final String? inviteeEmailMasked;
  final String? inviterName;
}

/// Shows an inline invitation context badge/banner on Login and Sign Up screens
/// whenever the user opened the app from an academy or parent invitation link.
class PendingInviteContextBanner extends StatefulWidget {
  const PendingInviteContextBanner({
    super.key,
    this.onResolved,
  });

  final ValueChanged<ResolvedMobileInviteContext?>? onResolved;

  @override
  State<PendingInviteContextBanner> createState() =>
      _PendingInviteContextBannerState();
}

class _PendingInviteContextBannerState
    extends State<PendingInviteContextBanner> {
  final PendingDeepLinkCoordinator _coordinator =
      sl<PendingDeepLinkCoordinator>();
  String? _loadedRoute;
  ResolvedMobileInviteContext? _resolved;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _coordinator.addListener(_syncRoute);
    _syncRoute();
  }

  @override
  void dispose() {
    _coordinator.removeListener(_syncRoute);
    super.dispose();
  }

  void _syncRoute() {
    final route = _coordinator.pendingRoute;
    if (route == _loadedRoute) return;
    _loadedRoute = route;

    final parsed = PendingDeepLinkCoordinator.parseInviteRoute(route);
    if (parsed == null) {
      if (mounted) {
        setState(() {
          _resolved = null;
          _loading = false;
        });
      }
      widget.onResolved?.call(null);
      return;
    }

    _fetchPreview(route!, parsed.kind, parsed.token);
  }

  Future<void> _fetchPreview(String route, String kind, String token) async {
    if (mounted) setState(() => _loading = true);
    try {
      final remote = sl<InvitationsRemoteDataSource>();
      ResolvedMobileInviteContext next;
      if (kind == 'organization') {
        final preview = await remote.getOrganizationInvitePreview(token);
        next = ResolvedMobileInviteContext(
          kind: kind,
          token: token,
          role: preview.role.toLowerCase() == 'parent' ? 'parent' : 'teacher',
          orgName: preview.orgName,
          inviteeEmailMasked: preview.inviteeEmailMasked,
          inviterName: preview.inviterName,
        );
      } else {
        final preview = await remote.getParentInvitePreview(token);
        next = ResolvedMobileInviteContext(
          kind: kind,
          token: token,
          role: 'parent',
          orgName: preview.orgName,
          inviteeEmailMasked: preview.inviteeEmailMasked,
        );
      }
      if (!mounted || _loadedRoute != route) return;
      setState(() {
        _resolved = next;
        _loading = false;
      });
      widget.onResolved?.call(next);
    } on Object {
      if (!mounted || _loadedRoute != route) return;
      setState(() {
        _resolved = null;
        _loading = false;
      });
      widget.onResolved?.call(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = _coordinator.pendingRoute;
    final parsed = PendingDeepLinkCoordinator.parseInviteRoute(route);
    if (parsed == null) return const SizedBox.shrink();

    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final resolved = _resolved;
    final roleLabel =
        (resolved?.role ?? (parsed.kind == 'parent' ? 'parent' : 'teacher')) ==
            'parent'
        ? 'Parent'
        : 'Teacher';

    final detailParts = <String>[
      if (resolved?.inviteeEmailMasked != null &&
          resolved!.inviteeEmailMasked!.isNotEmpty)
        'Sent to ${resolved.inviteeEmailMasked}',
      if (resolved?.inviterName != null && resolved!.inviterName!.isNotEmpty)
        'Invited by ${resolved.inviterName}',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: EduviaCard(
        highlighted: true,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: pallet.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.mark_email_read_outlined,
                size: 20,
                color: pallet.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      EduviaBadge(
                        label: parsed.kind == 'parent'
                            ? 'Enrollment Invite'
                            : 'Academy Invite',
                        variant: EduviaBadgeVariant.primarySoft,
                        compact: true,
                      ),
                      EduviaBadge(
                        label: roleLabel,
                        variant: EduviaBadgeVariant.outline,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    resolved != null
                        ? "You're invited to ${resolved.orgName} as $roleLabel"
                        : _loading
                        ? 'Loading invitation details…'
                        : 'Invitation context active',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detailParts.isNotEmpty
                        ? detailParts.join(' · ')
                        : 'Sign in or create your account to accept this invitation.',
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
