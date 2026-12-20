import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_org_section_views.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Organization SaaS Plan, AI Quota, Tuition Plans, Wallet & Invoices page.
class OrgPlanWalletPage extends StatelessWidget {
  const OrgPlanWalletPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return ProfileSubPageScaffold(
      title: 'Plan & wallet',
      subtitle: 'SaaS plan, AI quota, tuition tiers & payouts',
      embedded: embedded,
      child: user == null
          ? const EduviaEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No organization selected',
              description:
                  'Sign in with an academy account to manage billing and payouts.',
            )
          : ProfileOrganizationSectionView(
              sectionId: ProfileSectionId.orgPlanWallet,
              user: user,
            ),
    );
  }
}
