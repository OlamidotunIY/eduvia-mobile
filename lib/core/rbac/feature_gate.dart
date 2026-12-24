import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/rbac_cubit.dart';
import 'package:eduvia_mobile/core/rbac/rbac_state.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

extension RbacBuildContextX on BuildContext {
  RbacState watchRbac() => watch<RbacCubit>().state;
  RbacState readRbac() => read<RbacCubit>().state;

  bool watchCanView(AppFeature feature) => watchRbac().canView(feature);
  bool watchCanManage(AppFeature feature) => watchRbac().canManage(feature);
  bool watchIsReadOnly(AppFeature feature) => watchRbac().isReadOnly(feature);
}

enum FeatureGateMode { hide, disable }

/// Option C (Hybrid / Tiered Access) declarative feature wrapper.
class FeatureGate extends StatelessWidget {
  const FeatureGate({
    super.key,
    required this.feature,
    required this.child,
    this.requireManage = false,
    this.mode = FeatureGateMode.hide,
    this.fallback,
  });

  final AppFeature feature;
  final bool requireManage;
  final FeatureGateMode mode;
  final Widget? fallback;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rbac = context.watchRbac();
    final allowed =
        requireManage ? rbac.canManage(feature) : rbac.canView(feature);
    if (allowed) return child;

    if (mode == FeatureGateMode.disable) {
      return IgnorePointer(
        child: Opacity(opacity: 0.55, child: child),
      );
    }
    return fallback ?? const SizedBox.shrink();
  }
}

/// Option C read-only banner shown at the top of viewable-but-non-editable pages.
class ReadOnlyPermissionBanner extends StatelessWidget {
  const ReadOnlyPermissionBanner({
    super.key,
    required this.featureLabel,
    this.message,
  });

  final String featureLabel;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: pallet.muted.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pallet.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: pallet.mutedForeground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message ??
                  'View-only access for $featureLabel. Contact your organization owner to request edit permissions.',
              style: textTheme.bodySmall?.copyWith(
                color: pallet.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
