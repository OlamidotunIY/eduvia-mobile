import 'package:eduvia_mobile/core/common/cubits/app_user/app_user_cubit.dart';
import 'package:eduvia_mobile/core/common/data/country_region_timezones.dart';
import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_card.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_country_picker_field.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_section_header.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/profile/domain/entities/user_settings.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:eduvia_mobile/features/profile/presentation/bloc/user_settings_cubit.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/inline_editable_row.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_mode_switcher.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// General Profile information page with inline full-name and phone editing,
/// read-only verified email & role, and country/state selection with automatic
/// timezone resolution.
class GeneralProfilePage extends StatelessWidget {
  const GeneralProfilePage({
    super.key,
    this.embedded = false,
    this.profileBloc,
  });

  final bool embedded;
  final ProfileBloc? profileBloc;

  @override
  Widget build(BuildContext context) {
    final provided = profileBloc;
    if (provided != null) {
      return BlocProvider.value(
        value: provided,
        child: _GeneralProfileContent(embedded: embedded),
      );
    }
    return BlocProvider(
      create: (_) => sl<ProfileBloc>(),
      child: _GeneralProfileContent(embedded: embedded),
    );
  }
}

class _GeneralProfileContent extends StatefulWidget {
  const _GeneralProfileContent({required this.embedded});

  final bool embedded;

  @override
  State<_GeneralProfileContent> createState() => _GeneralProfileContentState();
}

class _GeneralProfileContentState extends State<_GeneralProfileContent> {
  @override
  void initState() {
    super.initState();
    context.read<UserSettingsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final userState = context.watch<AppUserCubit>().state;
    final user = userState is AppUserAuthenticated ? userState.user : null;

    return ProfileSubPageScaffold(
      title: 'General profile',
      subtitle: 'Personal identity, contact & regional defaults',
      embedded: widget.embedded,
      child: user == null
          ? const EduviaEmptyState(
              icon: Icons.person_outline_rounded,
              title: 'Signed out',
              description: 'Sign in to view your profile details.',
            )
          : MultiBlocListener(
              listeners: [
                BlocListener<ProfileBloc, ProfileState>(
                  listener: (context, state) {
                    if (state is ProfileUpdated) {
                      context.read<AuthBloc>().add(AuthUserUpdated(state.user));
                      showSnackBar(context, state.message);
                    } else if (state is ProfileError) {
                      showSnackBar(context, state.message);
                    }
                  },
                ),
                BlocListener<UserSettingsCubit, UserSettingsState>(
                  listener: (context, state) {
                    if (state is UserSettingsLoaded &&
                        state.errorMessage != null) {
                      showSnackBar(context, state.errorMessage!);
                    }
                  },
                ),
              ],
              child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
                builder: (context, settingsState) {
                  final profileUpdating =
                      context.watch<ProfileBloc>().state is ProfileUpdating;

                  if (settingsState is UserSettingsLoading ||
                      settingsState is UserSettingsInitial) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildIdentitySection(
                          context,
                          user: user,
                          savingName: profileUpdating,
                        ),
                        const SizedBox(height: 24),
                        const Loader(message: 'Loading regional settings…'),
                      ],
                    );
                  }

                  final loaded = settingsState is UserSettingsLoaded
                      ? settingsState
                      : null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildIdentitySection(
                        context,
                        user: user,
                        savingName: profileUpdating,
                      ),
                      const SizedBox(height: 24),
                      _buildRegionalSection(
                        context,
                        user: user,
                        loaded: loaded,
                      ),
                    ],
                  );
                },
              ),
            ),
    );
  }

  Widget _buildIdentitySection(
    BuildContext context, {
    required User user,
    required bool savingName,
  }) {
    final roleLabel = profileRoleLabel(user.role);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(title: 'Identity'),
        const SizedBox(height: 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            _InlineFullNameRow(
              firstName: user.firstName,
              lastName: user.lastName,
              saving: savingName,
              onSave: (first, last) async {
                context.read<ProfileBloc>().add(
                      ProfileNameUpdated(firstName: first, lastName: last),
                    );
              },
            ),
            ProfileActionRow(
              icon: Icons.mail_outline_rounded,
              title: 'Email address',
              subtitle: user.email,
              trailing: EduviaBadge(
                label: user.emailVerified ? 'Verified' : 'Pending',
                variant: user.emailVerified
                    ? EduviaBadgeVariant.primarySoft
                    : EduviaBadgeVariant.secondary,
                compact: true,
              ),
            ),
            ProfileActionRow(
              icon: Icons.badge_outlined,
              title: 'Role',
              subtitle: user.activeOrganizationRoleName != null
                  ? '$roleLabel · ${user.activeOrganizationRoleName}'
                  : roleLabel,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegionalSection(
    BuildContext context, {
    required User user,
    required UserSettingsLoaded? loaded,
  }) {
    final settings = loaded?.settings;
    final settingsCubit = context.read<UserSettingsCubit>();
    final activeTimezone = settings?.timezone ?? user.timezone;
    final selectedCountry =
        loaded?.countryCode ?? inferCountryForTimezone(activeTimezone) ?? 'NG';
    final states = statesForCountry(selectedCountry);
    final selectedState = (loaded?.stateName != null &&
            states.contains(loaded!.stateName))
        ? loaded.stateName!
        : (states.isNotEmpty ? states.first : null);
    final saving = loaded?.saving ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EduviaSectionHeader(
          title: 'Contact & regional defaults',
          subtitle: 'Selecting your region automatically derives your time zone',
        ),
        const SizedBox(height: 10),
        EduviaGroupedCard(
          borderless: true,
          children: [
            InlineEditableRow(
              icon: Icons.phone_outlined,
              label: 'Phone number',
              value: settings?.phoneNumber ?? '',
              placeholder: 'Add a phone number',
              hintText: '+234 800 000 0000',
              keyboardType: TextInputType.phone,
              saving: saving,
              onSave: (next) async {
                final ok = await settingsCubit.patchSettings({
                  'phoneNumber': next.isEmpty ? null : next,
                });
                if (ok && context.mounted) {
                  showSnackBar(context, 'Phone number updated.');
                }
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EduviaCountryPickerField(
                    selectedCode: selectedCountry,
                    enabled: !saving,
                    label: 'Country / Region',
                    onChanged: (nextCountry) async {
                      final nextStates = statesForCountry(nextCountry);
                      final nextState =
                          nextStates.isNotEmpty ? nextStates.first : null;
                      final derivedTz = resolveTimezoneForLocation(
                        nextCountry,
                        nextState,
                      );
                      final ok = await settingsCubit.saveLocationAndRegional(
                        countryCode: nextCountry,
                        stateName: nextState,
                        timezone: derivedTz,
                      );
                      if (ok && context.mounted) {
                        showSnackBar(
                          context,
                          'Region updated · Time zone set to $derivedTz',
                        );
                      }
                    },
                  ),
                  if (states.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    _LabeledDropdown(
                      label: 'State / Province',
                      value: selectedState,
                      enabled: !saving,
                      options: [
                        for (final s in states)
                          SettingsCatalogOption(value: s, label: s),
                      ],
                      onChanged: (nextState) async {
                        if (nextState == null) return;
                        final derivedTz = resolveTimezoneForLocation(
                          selectedCountry,
                          nextState,
                        );
                        final ok = await settingsCubit.saveLocationAndRegional(
                          countryCode: selectedCountry,
                          stateName: nextState,
                          timezone: derivedTz,
                        );
                        if (ok && context.mounted) {
                          showSnackBar(
                            context,
                            'State updated · Time zone set to $derivedTz',
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            ProfileActionRow(
              icon: Icons.schedule_rounded,
              title: 'Time zone',
              subtitle: activeTimezone.isNotEmpty ? activeTimezone : 'UTC',
              trailing: const EduviaBadge(
                label: 'Auto',
                variant: EduviaBadgeVariant.secondary,
                compact: true,
              ),
            ),
            if (settings != null &&
                (settings.catalog.languages.isNotEmpty ||
                    settings.catalog.currencies.isNotEmpty))
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (settings.catalog.languages.isNotEmpty)
                      _LabeledDropdown(
                        label: 'Language',
                        value: _matchCatalogValue(
                          settings.locale,
                          settings.catalog.languages,
                        ),
                        enabled: !saving,
                        options: settings.catalog.languages,
                        onChanged: (locale) async {
                          if (locale == null) return;
                          final ok = await settingsCubit.patchSettings({
                            'locale': locale,
                          });
                          if (ok && context.mounted) {
                            showSnackBar(context, 'Language preference saved.');
                          }
                        },
                      ),
                    if (settings.catalog.languages.isNotEmpty &&
                        settings.catalog.currencies.isNotEmpty)
                      const SizedBox(height: 14),
                    if (settings.catalog.currencies.isNotEmpty)
                      _LabeledDropdown(
                        label: 'Preferred currency',
                        value: _matchCatalogValue(
                          settings.defaultCurrency,
                          settings.catalog.currencies,
                        ),
                        enabled: !saving,
                        options: settings.catalog.currencies,
                        onChanged: (currency) async {
                          if (currency == null) return;
                          final ok = await settingsCubit.patchSettings({
                            'paymentMethods': {'defaultCurrency': currency},
                          });
                          if (ok && context.mounted) {
                            showSnackBar(context, 'Default currency updated.');
                          }
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  String? _matchCatalogValue(
    String current,
    List<SettingsCatalogOption> options,
  ) {
    for (final opt in options) {
      if (opt.value == current) return opt.value;
    }
    final short = current.split('-').first;
    for (final opt in options) {
      if (opt.value == short) return opt.value;
    }
    return options.isNotEmpty ? options.first.value : null;
  }
}

class _InlineFullNameRow extends StatefulWidget {
  const _InlineFullNameRow({
    required this.firstName,
    required this.lastName,
    required this.saving,
    required this.onSave,
  });

  final String firstName;
  final String lastName;
  final bool saving;
  final Future<void> Function(String firstName, String lastName) onSave;

  @override
  State<_InlineFullNameRow> createState() => _InlineFullNameRowState();
}

class _InlineFullNameRowState extends State<_InlineFullNameRow> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstCtrl;
  late final TextEditingController _lastCtrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: widget.firstName);
    _lastCtrl = TextEditingController(text: widget.lastName);
  }

  @override
  void didUpdateWidget(covariant _InlineFullNameRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing) {
      if (oldWidget.firstName != widget.firstName) {
        _firstCtrl.text = widget.firstName;
      }
      if (oldWidget.lastName != widget.lastName) {
        _lastCtrl.text = widget.lastName;
      }
    }
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    super.dispose();
  }

  void _startEditing() {
    _firstCtrl.text = widget.firstName;
    _lastCtrl.text = widget.lastName;
    setState(() => _editing = true);
  }

  void _cancel() {
    _firstCtrl.text = widget.firstName;
    _lastCtrl.text = widget.lastName;
    setState(() => _editing = false);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final first = _firstCtrl.text.trim();
    final last = _lastCtrl.text.trim();
    if (first == widget.firstName.trim() && last == widget.lastName.trim()) {
      setState(() => _editing = false);
      return;
    }
    await widget.onSave(first, last);
    if (mounted) {
      setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final fullName = '${widget.firstName} ${widget.lastName}'.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment:
            _editing ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: pallet.muted,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 18,
              color: pallet.foreground,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _editing
                ? Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Full name',
                          style: textTheme.labelMedium?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _firstCtrl,
                                autofocus: true,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: pallet.foreground,
                                ),
                                validator: (v) => (v?.trim().isEmpty ?? true)
                                    ? 'Required'
                                    : null,
                                decoration: const InputDecoration(
                                  hintText: 'First name',
                                  isDense: true,
                                ).applyDefaults(context.inputStyles.outlined),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _lastCtrl,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: pallet.foreground,
                                ),
                                validator: (v) => (v?.trim().isEmpty ?? true)
                                    ? 'Required'
                                    : null,
                                decoration: const InputDecoration(
                                  hintText: 'Last name',
                                  isDense: true,
                                ).applyDefaults(context.inputStyles.outlined),
                                onFieldSubmitted: (_) => _submit(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: widget.saving ? null : _cancel,
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              onPressed: widget.saving ? null : _submit,
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Full name',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fullName.isNotEmpty ? fullName : 'Not set',
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_editing)
            IconButton(
              tooltip: 'Edit full name',
              onPressed: widget.saving ? null : _startEditing,
              icon: Icon(
                Icons.edit_outlined,
                size: 18,
                color: pallet.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final List<SettingsCatalogOption> options;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelLarge),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          onChanged: enabled ? onChanged : null,
          decoration: const InputDecoration(
            isDense: true,
          ).applyDefaults(context.inputStyles.outlined),
          style: textTheme.bodyMedium?.copyWith(color: pallet.foreground),
          items: [
            for (final opt in options)
              DropdownMenuItem<String>(
                value: opt.value,
                child: Text(
                  opt.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
