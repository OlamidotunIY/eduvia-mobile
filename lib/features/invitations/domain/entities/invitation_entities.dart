import 'package:eduvia_mobile/features/billing/domain/entities/billing_entities.dart';

class OrganizationInvitePreview {
  const OrganizationInvitePreview({
    required this.id,
    required this.status,
    required this.expiresAt,
    required this.inviteeEmail,
    required this.inviteeEmailMasked,
    required this.role,
    required this.subjects,
    required this.accountExists,
    required this.orgId,
    required this.orgName,
    this.orgSlug,
    this.orgLogoUrl,
    this.inviterName,
  });

  final String id;
  final String status;
  final DateTime expiresAt;
  final String inviteeEmail;
  final String inviteeEmailMasked;
  final String role;
  final List<String> subjects;
  final bool accountExists;
  final String orgId;
  final String orgName;
  final String? orgSlug;
  final String? orgLogoUrl;
  final String? inviterName;

  factory OrganizationInvitePreview.fromJson(Map<String, dynamic> json) {
    final org = (json['organization'] as Map?)?.cast<String, dynamic>() ?? const {};
    final rawSubjects = json['subjects'];
    return OrganizationInvitePreview(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
          DateTime.now(),
      inviteeEmail: json['inviteeEmail']?.toString() ?? '',
      inviteeEmailMasked: json['inviteeEmailMasked']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Teacher',
      subjects: rawSubjects is List
          ? rawSubjects.whereType<String>().toList(growable: false)
          : const [],
      accountExists: json['accountExists'] == true,
      orgId: org['id']?.toString() ?? '',
      orgName: org['name']?.toString() ?? 'Academy',
      orgSlug: org['slug']?.toString(),
      orgLogoUrl: org['logoUrl']?.toString(),
      inviterName: json['inviterName']?.toString(),
    );
  }
}

class ParentInvitePreview {
  const ParentInvitePreview({
    required this.id,
    required this.status,
    required this.expiresAt,
    required this.inviteeEmail,
    required this.inviteeEmailMasked,
    this.inviteeName,
    this.studentNameHint,
    required this.accountExists,
    required this.orgId,
    required this.orgName,
    this.orgSlug,
    this.orgLogoUrl,
    required this.subjectId,
    required this.subjectName,
    required this.classroomId,
    required this.classroomName,
    required this.scheduleSummary,
    required this.lessonDurationMins,
    required this.maxStudents,
    required this.activeStudentCount,
    required this.offerPlan,
    required this.pricingMode,
    this.personalNote,
    required this.isFree,
    this.availablePlans = const [],
  });

  final String id;
  final String status;
  final DateTime expiresAt;
  final String inviteeEmail;
  final String inviteeEmailMasked;
  final String? inviteeName;
  final String? studentNameHint;
  final bool accountExists;
  final String orgId;
  final String orgName;
  final String? orgSlug;
  final String? orgLogoUrl;
  final String subjectId;
  final String subjectName;
  final String classroomId;
  final String classroomName;
  final String scheduleSummary;
  final int lessonDurationMins;
  final int maxStudents;
  final int activeStudentCount;
  final TuitionPlanOption offerPlan;
  final String pricingMode;
  final String? personalNote;
  final bool isFree;
  final List<TuitionPlanOption> availablePlans;

  factory ParentInvitePreview.fromJson(Map<String, dynamic> json) {
    final org = (json['organization'] as Map?)?.cast<String, dynamic>() ?? const {};
    final subject = (json['subject'] as Map?)?.cast<String, dynamic>() ?? const {};
    final classroom =
        (json['classroom'] as Map?)?.cast<String, dynamic>() ?? const {};
    final offer = (json['offer'] as Map?)?.cast<String, dynamic>() ?? const {};

    final pricingMode = offer['pricingMode']?.toString() ?? 'custom_price';
    final offerPrice = (offer['priceAmount'] as num?)?.toInt() ?? 0;
    final offerIsFree =
        offer['isFree'] == true ||
        pricingMode == 'waived_offline' ||
        offerPrice <= 0;

    final offerPlan = TuitionPlanOption(
      id: offer['planId']?.toString() ?? 'invite_offer',
      name: pricingMode == 'waived_offline'
          ? 'Direct Invite Offer (Waived)'
          : 'Direct Invite Offer',
      priceAmount: offerIsFree ? 0 : offerPrice,
      currency: (offer['currency']?.toString() ?? 'USD').toUpperCase(),
      billingInterval: offer['billingInterval']?.toString() ?? 'monthly',
      lessonsPerWeek: (offer['lessonsPerWeek'] as num?)?.toInt() ?? 2,
      lessonsPerInterval: (offer['lessonsPerInterval'] as num?)?.toInt() ?? 8,
      defaultFormat: offer['selectedFormat']?.toString() ?? 'one_on_one',
      allowOneOnOneUpgrade: false,
      allowExtraLessons: false,
      subjectId: subject['id']?.toString(),
      isInviteOffer: true,
      isFree: offerIsFree,
    );

    final rawPlans = json['availablePlans'];
    final availablePlans = rawPlans is List
        ? rawPlans
              .whereType<Map>()
              .map(
                (p) => TuitionPlanOption.fromJson(p.cast<String, dynamic>()),
              )
              .toList(growable: false)
        : const <TuitionPlanOption>[];

    return ParentInvitePreview(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
          DateTime.now(),
      inviteeEmail: json['inviteeEmail']?.toString() ?? '',
      inviteeEmailMasked: json['inviteeEmailMasked']?.toString() ?? '',
      inviteeName: json['inviteeName']?.toString(),
      studentNameHint: json['studentNameHint']?.toString(),
      accountExists: json['accountExists'] == true,
      orgId: org['id']?.toString() ?? '',
      orgName: org['name']?.toString() ?? 'Academy',
      orgSlug: org['slug']?.toString(),
      orgLogoUrl: org['logoUrl']?.toString(),
      subjectId: subject['id']?.toString() ?? '',
      subjectName: subject['name']?.toString() ?? 'Subject',
      classroomId: classroom['id']?.toString() ?? '',
      classroomName: classroom['name']?.toString() ?? 'Classroom',
      scheduleSummary: classroom['scheduleSummary']?.toString() ?? '',
      lessonDurationMins:
          (classroom['lessonDurationMins'] as num?)?.toInt() ?? 60,
      maxStudents: (classroom['maxStudents'] as num?)?.toInt() ?? 1,
      activeStudentCount:
          (classroom['activeStudentCount'] as num?)?.toInt() ?? 0,
      offerPlan: offerPlan,
      pricingMode: pricingMode,
      personalNote: offer['personalNote']?.toString(),
      isFree: offerIsFree,
      availablePlans: availablePlans,
    );
  }
}
