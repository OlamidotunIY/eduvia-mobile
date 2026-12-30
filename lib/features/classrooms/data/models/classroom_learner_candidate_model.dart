/// Purpose: Data model for an organization learner eligible to be enrolled in a classroom.
/// Responsibilities: Parses GET /organizations/:orgId/classrooms/:classroomId/learner-candidates items.
/// Non-responsibilities: Does not perform network calls or UI rendering.
/// Collaborators: ClassroomsRemoteDataSource, showEnrollLearnersSheet.
class ClassroomLearnerCandidateModel {
  const ClassroomLearnerCandidateModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.image,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? image;

  String get displayName {
    final full = '$firstName $lastName'.trim();
    return full.isNotEmpty ? full : email;
  }

  factory ClassroomLearnerCandidateModel.fromJson(Map<String, dynamic> json) {
    return ClassroomLearnerCandidateModel(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      image: json['image']?.toString(),
    );
  }
}

/// Purpose: Lightweight tuition plan option loaded for parent invitations.
/// Responsibilities: Parses GET /orgs/:orgId/subscription-plans?activeOnly=true items.
/// Non-responsibilities: Does not handle Stripe checkout or plan editing.
/// Collaborators: ClassroomsRemoteDataSource, showInviteParentSheet.
class OrgTuitionPlanOption {
  const OrgTuitionPlanOption({
    required this.id,
    required this.name,
    this.currency,
    this.priceAmount,
    this.billingInterval,
  });

  final String id;
  final String name;
  final String? currency;
  final int? priceAmount;
  final String? billingInterval;

  factory OrgTuitionPlanOption.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['priceAmount'] ?? json['priceMinor'] ?? json['monthlyPriceMinor'];
    return OrgTuitionPlanOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Tuition plan',
      currency: json['currency']?.toString(),
      priceAmount: rawPrice is num ? rawPrice.round() : int.tryParse(rawPrice?.toString() ?? ''),
      billingInterval: (json['billingInterval'] ?? json['billingCycle'])?.toString(),
    );
  }
}
