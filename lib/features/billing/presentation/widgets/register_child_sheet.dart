import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';
import 'package:flutter/material.dart';

const kChildGradeLevels = [
  'Kindergarten',
  'Grade 1',
  'Grade 2',
  'Grade 3',
  'Grade 4',
  'Grade 5',
  'Grade 6',
  'Grade 7 (JSS 1)',
  'Grade 8 (JSS 2)',
  'Grade 9 (JSS 3)',
  'Grade 10 (SSS 1)',
  'Grade 11 (SSS 2)',
  'Grade 12 (SSS 3)',
];

/// Modal sheet enabling a parent to create a learner child account inline
/// inside an invitation, enrollment, or My Children screen.
Future<ParentChildProfile?> showRegisterChildSheet(
  BuildContext context, {
  String? suggestedNameHint,
}) {
  return showModalBottomSheet<ParentChildProfile>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RegisterChildSheet(suggestedNameHint: suggestedNameHint),
  );
}

class _RegisterChildSheet extends StatefulWidget {
  const _RegisterChildSheet({this.suggestedNameHint});

  final String? suggestedNameHint;

  @override
  State<_RegisterChildSheet> createState() => _RegisterChildSheetState();
}

class _RegisterChildSheetState extends State<_RegisterChildSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '2014-06-15');
  String _gradeLevel = 'Grade 6';
  String? _countryCode;
  List<({String code, String name})> _countries = const [];
  bool _submitting = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    final parts = (widget.suggestedNameHint ?? '').trim().split(RegExp(r'\s+'));
    _firstNameCtrl = TextEditingController(
      text: parts.isNotEmpty ? parts.first : '',
    );
    _lastNameCtrl = TextEditingController(
      text: parts.length > 1 ? parts.sublist(1).join(' ') : '',
    );
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final response = await sl<ApiClient>().dio.get<List<dynamic>>(
        '/marketplace/countries',
      );
      final list = <({String code, String name})>[];
      for (final raw in response.data ?? const []) {
        if (raw is Map<String, dynamic>) {
          final code = raw['code']?.toString().trim().toUpperCase();
          final name = raw['name']?.toString().trim();
          if (code != null && code.isNotEmpty && name != null && name.isNotEmpty) {
            list.add((code: code, name: name));
          }
        }
      }
      if (!mounted) return;
      setState(() => _countries = list);
    } on Object {
      // Leave country picker empty; backend resolves parent's saved countryCode or validates explicitly.
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() {
      _submitting = true;
      _errorMsg = null;
    });
    try {
      final created = await sl<BillingRemoteDataSource>().registerChild(
        firstName: _firstNameCtrl.text,
        lastName: _lastNameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        dateOfBirth: _dobCtrl.text.trim(),
        gradeLevel: _gradeLevel,
        countryCode: _countryCode,
      );
      if (mounted) Navigator.of(context).pop(created);
    } on Object catch (err) {
      if (mounted) {
        setState(() {
          _errorMsg = err.toString();
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final inputTheme =
        Theme.of(context).extension<AppInputStyles>()?.outlined ??
        Theme.of(context).inputDecorationTheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Register a child', style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                'Create your child\'s learner profile so they can enroll in classrooms.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              if (_errorMsg != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMsg!,
                  style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'First name',
                      ).applyDefaults(inputTheme),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Last name',
                      ).applyDefaults(inputTheme),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Child login email',
                ).applyDefaults(inputTheme),
                validator: (v) =>
                    v == null || !v.contains('@') ? 'Valid email required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Child password',
                ).applyDefaults(inputTheme),
                validator: (v) =>
                    v == null || v.length < 6 ? 'Minimum 6 characters' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _dobCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Date of birth (YYYY-MM-DD)',
                      ).applyDefaults(inputTheme),
                      validator: (v) => v == null || v.trim().length < 10
                          ? 'Use YYYY-MM-DD'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _gradeLevel,
                      decoration: const InputDecoration(
                        labelText: 'Grade level',
                      ).applyDefaults(inputTheme),
                      items: kChildGradeLevels
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(growable: false),
                      onChanged: (v) {
                        if (v != null) setState(() => _gradeLevel = v);
                      },
                    ),
                  ),
                ],
              ),
              if (_countries.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _countryCode,
                  decoration: const InputDecoration(
                    labelText: 'Country (optional — inherits parent country)',
                  ).applyDefaults(inputTheme),
                  items: _countries
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.code,
                          child: Text(c.name),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (v) => setState(() => _countryCode = v),
                ),
              ],
              const SizedBox(height: 20),
              EduviaButton(
                label: 'Create child profile',
                loadingLabel: 'Registering…',
                isLoading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
