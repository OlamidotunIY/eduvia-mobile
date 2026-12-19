import 'package:eduvia_mobile/core/common/cubits/app_workspace_mode/app_workspace_mode_cubit.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_country_picker_field.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_unauth_scaffold.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_button_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eduvia_mobile/features/onboarding/domain/entities/create_organization_input.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/validators/onboarding_validators.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:eduvia_mobile/features/onboarding/presentation/widgets/onboarding_text_field.dart';
import 'package:eduvia_mobile/router/paths/onboarding_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Academy creation screen mirroring `eduvia-web/src/features/organization/
/// presentation/pages/create-organization.page.tsx`.
class CreateOrganizationPage extends StatelessWidget {
  const CreateOrganizationPage({super.key, this.onboardingBloc});

  final OnboardingBloc? onboardingBloc;

  @override
  Widget build(BuildContext context) {
    final providedBloc = onboardingBloc;
    if (providedBloc != null) {
      return BlocProvider.value(
        value: providedBloc,
        child: const _CreateOrganizationView(),
      );
    }
    return BlocProvider(
      create: (_) => sl<OnboardingBloc>()..add(const OnboardingContextLoaded()),
      child: const _CreateOrganizationView(),
    );
  }
}

class _CreateOrganizationView extends StatefulWidget {
  const _CreateOrganizationView();

  @override
  State<_CreateOrganizationView> createState() =>
      _CreateOrganizationViewState();
}

class _CreateOrganizationViewState extends State<_CreateOrganizationView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _slugController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedCountry = 'NG';
  bool _slugTouched = false;
  bool _initializedFromContext = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_emailController.text.isEmpty) {
      final authState = context.read<AuthBloc>().state;
      if (authState is Authenticated && authState.user.email.isNotEmpty) {
        _emailController.text = authState.user.email;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _onNameChanged(String value) {
    if (!_slugTouched) {
      _slugController.text = OnboardingValidators.slugifyAcademyName(value);
    }
  }

  void _submit(OnboardingBloc bloc) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final authState = context.read<AuthBloc>().state;
    final timezone = authState is Authenticated &&
            authState.user.timezone.isNotEmpty
        ? authState.user.timezone
        : DateTime.now().timeZoneName;

    bloc.add(
      OnboardingOrganizationSubmitted(
        CreateOrganizationInput(
          name: _nameController.text.trim(),
          slug: _slugController.text.trim(),
          description: _descriptionController.text.trim(),
          contactEmail: _emailController.text.trim(),
          country: _selectedCountry.trim().toUpperCase(),
          timezone: timezone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return EduviaUnauthScaffold(
      child: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state is OnboardingInitial &&
              !_initializedFromContext &&
              state.signupCountry != null) {
            _initializedFromContext = true;
            setState(() => _selectedCountry = state.signupCountry!);
          }
          if (state is OnboardingOrganizationCreated) {
            try {
              context.read<AppWorkspaceModeCubit>().switchToDashboard(state.user);
            } on Object {
              // Isolated widget tests may omit AppWorkspaceModeCubit.
            }
            context.read<AuthBloc>().add(AuthUserUpdated(state.user));
          }
        },
        builder: (context, state) {
          if (state is OnboardingOrganizationProvisioning) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  RepaintBoundary(
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        color: pallet.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('ORGANIZATION CREATED', style: textTheme.labelSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Setting up your workspace',
                    style: textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We are assigning you as the organization owner. This screen will continue automatically as soon as your academy workspace is ready.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final isSubmitting = state is OnboardingOrganizationSubmitting;
          final errorMessage =
              state is OnboardingFailure ? state.message : null;

          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton(
                  style: context.buttonStyles.link,
                  onPressed: isSubmitting
                      ? null
                      : () => context.go(OnboardingPaths.organizationChoice),
                  child: const Text('← Back to workspace options'),
                ),
                const SizedBox(height: 16),
                const OnboardingHeader(
                  eyebrow: 'Teacher onboarding',
                  title: 'Create your academy',
                  description:
                      'You will become the academy administrator. You can publish on the Eduvia Marketplace immediately or manage visibility anytime from Dashboard Settings.',
                ),
                const SizedBox(height: 28),
                OnboardingTextField(
                  label: 'Academy name',
                  hintText: 'Summit STEM Academy',
                  controller: _nameController,
                  validator: OnboardingValidators.academyName,
                  enabled: !isSubmitting,
                  onChanged: _onNameChanged,
                ),
                const SizedBox(height: 20),
                OnboardingTextField(
                  label: 'Academy URL slug',
                  hintText: 'summit-stem-academy',
                  controller: _slugController,
                  validator: OnboardingValidators.academySlug,
                  enabled: !isSubmitting,
                  onChanged: (_) => _slugTouched = true,
                ),
                const SizedBox(height: 20),
                OnboardingTextField(
                  label: 'Short description (shown on marketplace cards)',
                  hintText:
                      'Specialists in Mathematics, Sciences & live tutoring.',
                  controller: _descriptionController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  enabled: !isSubmitting,
                ),
                const SizedBox(height: 20),
                OnboardingTextField(
                  label: 'Contact email',
                  hintText: 'academy@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: OnboardingValidators.contactEmail,
                  enabled: !isSubmitting,
                ),
                const SizedBox(height: 20),
                EduviaCountryPickerField(
                  label: 'Country',
                  selectedCode: _selectedCountry,
                  enabled: !isSubmitting,
                  onChanged: (code) => setState(() => _selectedCountry = code),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pallet.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: pallet.border),
                  ),
                  child: Text(
                    'Next step after creation: upload your showcase image and publish at least one tuition plan in Marketplace Setup on web to open for student enrollments and teacher hiring.',
                    style: textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: pallet.destructiveSoft,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Text(
                      errorMessage,
                      style: textTheme.bodyMedium?.copyWith(
                        color: pallet.destructiveForeground,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                EduviaButton(
                  label: 'Create academy',
                  loadingLabel: 'Creating organization…',
                  isLoading: isSubmitting,
                  onPressed: isSubmitting
                      ? null
                      : () => _submit(context.read<OnboardingBloc>()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
