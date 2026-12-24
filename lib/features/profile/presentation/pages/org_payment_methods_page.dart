import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/rbac/app_feature.dart';
import 'package:eduvia_mobile/core/rbac/feature_gate.dart';
import 'package:eduvia_mobile/features/billing/presentation/widgets/payment_methods_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Standalone Organization Billing & Payment Methods page.
class OrgPaymentMethodsPage extends StatelessWidget {
  const OrgPaymentMethodsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final orgId = userState is AppUserAuthenticated
        ? userState.user.activeOrganizationId
        : null;
    final isReadOnly =
        context.watchIsReadOnly(AppFeature.orgBillingPaymentMethods);

    return ProfileSubPageScaffold(
      title: 'Billing & payment methods',
      subtitle: 'Saved organization cards & default billing method',
      embedded: embedded,
      child: orgId == null || orgId.isEmpty
          ? const EduviaEmptyState(
              icon: Icons.credit_card_outlined,
              title: 'No organization selected',
              description:
                  'Select an active organization to manage billing and payment methods.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isReadOnly) ...[
                  const ReadOnlyPermissionBanner(
                    featureLabel: 'Billing & payment methods',
                  ),
                  const SizedBox(height: 16),
                ],
                FeatureGate(
                  feature: AppFeature.orgBillingPaymentMethods,
                  requireManage: true,
                  mode: FeatureGateMode.disable,
                  child: PaymentMethodsSection(
                    orgId: orgId,
                    showGeneralPaymentPreferences: false,
                  ),
                ),
              ],
            ),
    );
  }
}
