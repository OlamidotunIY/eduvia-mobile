import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_error_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/inline_editable_row.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_preference_controls.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Personal educator payout cadence and destination reference page.
class TeacherPayoutsPage extends StatefulWidget {
  const TeacherPayoutsPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TeacherPayoutsPage> createState() => _TeacherPayoutsPageState();
}

class _TeacherPayoutsPageState extends State<TeacherPayoutsPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  Future<void> _updateTeaching(
    UserSettings settings,
    TeachingSettings nextTeaching, {
    String? successMessage,
  }) async {
    final ok = await context.read<UserSettingsCubit>().patchSettings(
      {'teaching': nextTeaching.toJson()},
      optimistic: settings.copyWith(teaching: nextTeaching),
    );
    if (!mounted) return;
    if (ok && successMessage != null) {
      showSnackBar(context, successMessage);
    } else if (!ok) {
      showSnackBar(context, 'Failed to save payout preferences.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Payouts',
      subtitle: 'Settlement frequency & payout destination reference',
      embedded: widget.embedded,
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        builder: (context, state) {
          return switch (state) {
            UserSettingsInitial() || UserSettingsLoading() => const Loader(
                message: 'Loading payout preferences…',
              ),
            UserSettingsFailure(:final message) => EduviaErrorState(
                message: message,
                onRetry: () =>
                    context.read<UserSettingsCubit>().load(force: true),
              ),
            UserSettingsLoaded(:final settings, :final saving) =>
              _buildContent(settings, saving),
          };
        },
      ),
    );
  }

  Widget _buildContent(UserSettings settings, bool saving) {
    final density = context.visualDensity;
    final t = settings.teaching;
    final catalog = settings.catalog;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Educator payouts',
          subtitle: 'Personal settlement cadence & bank destination',
        ),
        SizedBox(height: density.compactMode ? 7 : 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            if (catalog.payoutSchedules.isNotEmpty)
              Padding(
                padding: density.cardPadding,
                child: ProfileLabeledDropdown(
                  label: 'Payout cadence',
                  value: t.payoutSchedule,
                  enabled: !saving,
                  options: catalog.payoutSchedules,
                  onChanged: (value) {
                    if (value == null) return;
                    _updateTeaching(
                      settings,
                      t.copyWith(payoutSchedule: value),
                    );
                  },
                ),
              )
            else
              ProfileActionRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Payout cadence',
                subtitle: t.payoutSchedule,
              ),
            InlineEditableRow(
              icon: Icons.account_balance_outlined,
              label: 'Payout destination reference',
              value: t.bankAccount ?? '',
              placeholder: 'Not added yet',
              hintText: 'Bank / IBAN / payout destination',
              saving: saving,
              onSave: (next) => _updateTeaching(
                settings,
                next.trim().isEmpty
                    ? t.copyWith(clearBankAccount: true)
                    : t.copyWith(bankAccount: next.trim()),
                successMessage: 'Payout destination saved.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
