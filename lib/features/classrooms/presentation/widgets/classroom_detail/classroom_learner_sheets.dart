/// Purpose: Real Enroll Learners and Invite Parent draggable sheets for ClassroomDetailPage (P4).
/// Responsibilities: Loads eligible learner candidates and active tuition plans, validates inputs, posts enrollments/invitations via ClassroomsRemoteDataSource, and reports success/failure.
/// Non-responsibilities: Does not mutate ClassroomDetailBloc directly; returns true so the caller reloads classroom learners.
/// Collaborators: showEduviaDraggableSheet, ClassroomsRemoteDataSource, ClassroomDetailPage.
import 'package:eduvia_mobile/core/common/widgets/eduvia_draggable_sheet.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/error/exceptions.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/classrooms/data/datasources/classrooms_remote_data_source.dart';
import 'package:eduvia_mobile/features/classrooms/data/models/classroom_learner_candidate_model.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _supportedCurrencies = ['USD', 'CAD', 'GBP', 'EUR', 'NGN'];

Future<bool> showEnrollLearnersSheet({
  required BuildContext context,
  required String organizationId,
  required String classroomId,
  required String classroomName,
}) async {
  final result = await showEduviaDraggableSheet<bool>(
    context: context,
    initialChildSize: 0.72,
    minChildSize: 0.45,
    maxChildSize: 0.92,
    builder: (sheetCtx, scrollController) => _EnrollLearnersSheetBody(
      organizationId: organizationId,
      classroomId: classroomId,
      classroomName: classroomName,
      scrollController: scrollController,
    ),
  );
  return result == true;
}

class _EnrollLearnersSheetBody extends StatefulWidget {
  const _EnrollLearnersSheetBody({
    required this.organizationId,
    required this.classroomId,
    required this.classroomName,
    required this.scrollController,
  });

  final String organizationId;
  final String classroomId;
  final String classroomName;
  final ScrollController scrollController;

  @override
  State<_EnrollLearnersSheetBody> createState() =>
      _EnrollLearnersSheetBodyState();
}

class _EnrollLearnersSheetBodyState extends State<_EnrollLearnersSheetBody> {
  final _dataSource = sl<ClassroomsRemoteDataSource>();
  final _searchController = TextEditingController();

  List<ClassroomLearnerCandidateModel> _candidates = const [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String? _enrollingStudentId;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCandidates() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _dataSource.listLearnerCandidates(
        organizationId: widget.organizationId,
        classroomId: widget.classroomId,
      );
      if (!mounted) return;
      setState(() {
        _candidates = list;
        _loading = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load eligible learners.';
        _loading = false;
      });
    }
  }

  Future<void> _enroll(ClassroomLearnerCandidateModel candidate) async {
    setState(() => _enrollingStudentId = candidate.id);
    try {
      await _dataSource.enrollStudent(
        organizationId: widget.organizationId,
        classroomId: widget.classroomId,
        studentId: candidate.id,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _enrollingStudentId = null;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _enrollingStudentId = null;
        _error = 'Failed to enroll ${candidate.displayName}.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _candidates
        : _candidates
            .where(
              (c) =>
                  c.displayName.toLowerCase().contains(q) ||
                  c.email.toLowerCase().contains(q),
            )
            .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enroll learners',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'Add an eligible learner to ${widget.classroomName}.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search by name or email...',
                  prefixIcon: const Icon(LucideIcons.search, size: 16),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? SingleChildScrollView(
                      controller: widget.scrollController,
                      padding: const EdgeInsets.all(24),
                      child: EduviaEmptyState(
                        icon: LucideIcons.users,
                        title: _candidates.isEmpty
                            ? 'No eligible learners yet'
                            : 'No matching learners',
                        description: _candidates.isEmpty
                            ? 'Invite a parent first so their child appears in this list.'
                            : 'Try a different search term.',
                      ),
                    )
                  : ListView.separated(
                      controller: widget.scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final candidate = filtered[i];
                        final isBusy = _enrollingStudentId == candidate.id;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                pallet.primary.withValues(alpha: 0.14),
                            child: Text(
                              candidate.displayName.isNotEmpty
                                  ? candidate.displayName[0].toUpperCase()
                                  : 'L',
                              style: textTheme.labelMedium?.copyWith(
                                color: pallet.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(
                            candidate.displayName,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            candidate.email,
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                          trailing: FilledButton(
                            onPressed: _enrollingStudentId != null
                                ? null
                                : () => _enroll(candidate),
                            child: isBusy
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Enroll'),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

Future<bool> showInviteParentSheet({
  required BuildContext context,
  required String organizationId,
  required String classroomId,
  required String classroomName,
}) async {
  final result = await showEduviaDraggableSheet<bool>(
    context: context,
    initialChildSize: 0.85,
    minChildSize: 0.55,
    maxChildSize: 0.95,
    builder: (sheetCtx, scrollController) => _InviteParentSheetBody(
      organizationId: organizationId,
      classroomId: classroomId,
      classroomName: classroomName,
      scrollController: scrollController,
    ),
  );
  return result == true;
}

class _InviteParentSheetBody extends StatefulWidget {
  const _InviteParentSheetBody({
    required this.organizationId,
    required this.classroomId,
    required this.classroomName,
    required this.scrollController,
  });

  final String organizationId;
  final String classroomId;
  final String classroomName;
  final ScrollController scrollController;

  @override
  State<_InviteParentSheetBody> createState() => _InviteParentSheetBodyState();
}

class _InviteParentSheetBodyState extends State<_InviteParentSheetBody> {
  final _dataSource = sl<ClassroomsRemoteDataSource>();
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _parentNameCtrl = TextEditingController();
  final _studentHintCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _lessonsPerWeekCtrl = TextEditingController(text: '2');
  final _noteCtrl = TextEditingController();

  List<OrgTuitionPlanOption> _plans = const [];
  bool _loadingPlans = true;
  String _pricingMode = 'waived_offline';
  String? _selectedPlanId;
  String? _currency;
  String _billingInterval = 'monthly';
  String _selectedFormat = 'one_on_one';
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _parentNameCtrl.dispose();
    _studentHintCtrl.dispose();
    _priceCtrl.dispose();
    _lessonsPerWeekCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPlans() async {
    try {
      final plans = await _dataSource.listActiveTuitionPlans(
        organizationId: widget.organizationId,
      );
      if (!mounted) return;
      setState(() {
        _plans = plans;
        _selectedPlanId = plans.isNotEmpty ? plans.first.id : null;
        _loadingPlans = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingPlans = false);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_pricingMode == 'existing_plan' &&
        (_selectedPlanId == null || _selectedPlanId!.isEmpty)) {
      setState(() => _error = 'Please select an active tuition plan.');
      return;
    }
    if (_pricingMode == 'custom_price') {
      if (_currency == null || _currency!.isEmpty) {
        setState(() => _error = 'Please select a currency for custom tuition.');
        return;
      }
      final parsedMajor = double.tryParse(_priceCtrl.text.trim());
      if (parsedMajor == null || parsedMajor < 0) {
        setState(() => _error = 'Enter a valid tuition amount.');
        return;
      }
    }

    final payload = <String, dynamic>{
      'inviteeEmail': _emailCtrl.text.trim(),
      'classroomId': widget.classroomId,
      'pricingMode': _pricingMode,
      'selectedFormat': _selectedFormat,
    };
    if (_parentNameCtrl.text.trim().isNotEmpty) {
      payload['inviteeName'] = _parentNameCtrl.text.trim();
    }
    if (_studentHintCtrl.text.trim().isNotEmpty) {
      payload['studentNameHint'] = _studentHintCtrl.text.trim();
    }
    if (_noteCtrl.text.trim().isNotEmpty) {
      payload['personalNote'] = _noteCtrl.text.trim();
    }
    final lessons = int.tryParse(_lessonsPerWeekCtrl.text.trim());
    if (lessons != null && lessons >= 1 && lessons <= 14) {
      payload['lessonsPerWeek'] = lessons;
    }
    if (_pricingMode == 'existing_plan') {
      payload['planId'] = _selectedPlanId;
    } else if (_pricingMode == 'custom_price') {
      final parsedMajor = double.parse(_priceCtrl.text.trim());
      payload['priceAmount'] = (parsedMajor * 100).round();
      payload['currency'] = _currency;
      payload['billingInterval'] = _billingInterval;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await _dataSource.createParentInvitation(
        organizationId: widget.organizationId,
        payload: payload,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ServerException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Unable to send invitation right now.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            'Invite parent',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            'Send a direct enrollment link for ${widget.classroomName}.',
            style: textTheme.bodySmall?.copyWith(color: pallet.mutedForeground),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Parent email *',
              hintText: 'parent@example.com',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            validator: (v) {
              final value = v?.trim() ?? '';
              if (value.isEmpty || !value.contains('@')) {
                return 'Enter a valid email address.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _parentNameCtrl,
            decoration: InputDecoration(
              labelText: 'Parent name (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _studentHintCtrl,
            decoration: InputDecoration(
              labelText: 'Child name hint (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tuition option',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _pricingMode,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            items: [
              const DropdownMenuItem(
                value: 'waived_offline',
                child: Text('Waived / settled offline'),
              ),
              DropdownMenuItem(
                value: 'existing_plan',
                child: Text(
                  _loadingPlans
                      ? 'Existing tuition plan (loading...)'
                      : 'Existing tuition plan (${_plans.length})',
                ),
              ),
              const DropdownMenuItem(
                value: 'custom_price',
                child: Text('Custom tuition price'),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _pricingMode = v);
            },
          ),
          if (_pricingMode == 'existing_plan') ...[
            const SizedBox(height: 12),
            if (_loadingPlans)
              const LinearProgressIndicator()
            else if (_plans.isEmpty)
              Text(
                'No active tuition plans found. Choose Custom price or Waived/offline.',
                style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _selectedPlanId,
                decoration: InputDecoration(
                  labelText: 'Select plan *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                items: _plans
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.id,
                        child: Text(p.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedPlanId = v),
              ),
          ],
          if (_pricingMode == 'custom_price') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Amount *',
                      hintText: '120.00',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _currency,
                    decoration: InputDecoration(
                      labelText: 'Currency *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    items: _supportedCurrencies
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _currency = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _billingInterval,
              decoration: InputDecoration(
                labelText: 'Billing interval',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                DropdownMenuItem(value: 'quarterly', child: Text('Quarterly')),
                DropdownMenuItem(value: 'annually', child: Text('Annually')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _billingInterval = v);
              },
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedFormat,
                  decoration: InputDecoration(
                    labelText: 'Format',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'one_on_one',
                      child: Text('1-on-1 Private'),
                    ),
                    DropdownMenuItem(
                      value: 'group',
                      child: Text('Group Class'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedFormat = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _lessonsPerWeekCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Lessons / week',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _noteCtrl,
            maxLines: 3,
            maxLength: 1000,
            decoration: InputDecoration(
              labelText: 'Personal note (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: textTheme.bodySmall?.copyWith(color: pallet.destructive),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            icon: _submitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.send, size: 16),
            label: Text(_submitting ? 'Sending...' : 'Send invitation'),
          ),
        ],
      ),
    );
  }
}
