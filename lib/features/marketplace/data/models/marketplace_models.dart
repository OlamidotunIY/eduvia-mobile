import 'package:eduvia_mobile/features/marketplace/domain/entities/marketplace_entities.dart';

class MarketplaceModels {
  static List<PlatformSubjectCategoryGroup> groupTaxonomy(List<dynamic> raw) {
    final grouped = <String, List<String>>{};
    for (final item in raw.whereType<Map<String, dynamic>>()) {
      final category = (item['category'] as String? ?? '').trim();
      final name = (item['name'] as String? ?? '').trim();
      if (category.isEmpty || name.isEmpty) continue;
      grouped.putIfAbsent(category, () => []).add(name);
    }
    return grouped.entries
        .map(
          (entry) => PlatformSubjectCategoryGroup(
            category: entry.key,
            subjectNames: entry.value,
          ),
        )
        .toList(growable: false);
  }

  static MarketplaceOrganization organizationFromJson(
    Map<String, dynamic> json,
  ) {
    final rawSubjects = json['subjects'];
    final subjects = rawSubjects is List
        ? rawSubjects
              .whereType<Map<String, dynamic>>()
              .map(subjectFromJson)
              .toList(growable: false)
        : const <MarketplaceSubject>[];

    final rawPrice = json['startingPrice'];
    final startingPrice = rawPrice is Map<String, dynamic>
        ? MarketplaceStartingPrice(
            amount: (rawPrice['amount'] as num?)?.toInt() ?? 0,
            currency: rawPrice['currency'] as String? ?? 'USD',
            billingInterval: rawPrice['billingInterval'] as String? ?? 'monthly',
            lessonsPerInterval:
                (rawPrice['lessonsPerInterval'] as num?)?.toInt() ?? 0,
          )
        : null;

    return MarketplaceOrganization(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Academy',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      logoUrl: json['logoUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      websiteUrl: json['websiteUrl'] as String?,
      country: json['country'] as String? ?? '',
      supportedCountries: _stringList(json['supportedCountries']),
      timezone: json['timezone'] as String? ?? 'UTC',
      acceptingTeachers: json['acceptingTeachers'] == true,
      acceptingTeachersFor: _stringList(json['acceptingTeachersFor']),
      subjects: subjects,
      teacherCount: (json['teacherCount'] as num?)?.toInt() ?? 0,
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      activePlansCount: (json['activePlansCount'] as num?)?.toInt() ?? 0,
      startingPrice: startingPrice,
    );
  }

  static MarketplaceSubject subjectFromJson(Map<String, dynamic> json) {
    return MarketplaceSubject(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
    );
  }

  static MarketplaceOrganizationDetail organizationDetailFromJson(
    Map<String, dynamic> json,
  ) {
    final rawSubjects = json['subjects'];
    final subjects = rawSubjects is List
        ? rawSubjects
              .whereType<Map<String, dynamic>>()
              .map(subjectFromJson)
              .toList(growable: false)
        : const <MarketplaceSubject>[];

    final rawPlans = json['plans'];
    final plans = rawPlans is List
        ? rawPlans
              .whereType<Map<String, dynamic>>()
              .map(planFromJson)
              .toList(growable: false)
        : const <MarketplacePlan>[];

    final rawFaqs = json['marketplaceFaqs'];
    final faqs = rawFaqs is List
        ? rawFaqs
              .whereType<Map<String, dynamic>>()
              .map(
                (faq) => MarketplaceFaq(
                  question: faq['question'] as String? ?? '',
                  answer: faq['answer'] as String? ?? '',
                ),
              )
              .where((f) => f.question.isNotEmpty)
              .toList(growable: false)
        : const <MarketplaceFaq>[];

    return MarketplaceOrganizationDetail(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Academy',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      logoUrl: json['logoUrl'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      websiteUrl: json['websiteUrl'] as String?,
      country: json['country'] as String? ?? '',
      acceptingTeachers: json['acceptingTeachers'] == true,
      acceptingTeachersFor: _stringList(json['acceptingTeachersFor']),
      subjects: subjects,
      plans: plans,
      faqs: faqs,
      teacherCount: (json['teacherCount'] as num?)?.toInt() ?? 0,
      studentCount: (json['studentCount'] as num?)?.toInt() ?? 0,
      activeClassroomCount:
          (json['activeClassroomCount'] as num?)?.toInt() ?? 0,
    );
  }

  static MarketplacePlan planFromJson(Map<String, dynamic> json) {
    return MarketplacePlan(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? 'Plan',
      description: json['description'] as String?,
      subjectId: json['subjectId']?.toString(),
      appliesToAllSubjects: json['appliesToAllSubjects'] == true,
      subjectIds: _stringList(json['subjectIds']),
      subjectName: json['subjectName'] as String? ?? 'All subjects',
      priceAmount: (json['priceAmount'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'USD',
      billingInterval: json['billingInterval'] as String? ?? 'monthly',
      lessonsPerWeek: (json['lessonsPerWeek'] as num?)?.toInt() ?? 0,
      lessonsPerInterval: (json['lessonsPerInterval'] as num?)?.toInt() ?? 0,
      defaultFormat: json['defaultFormat'] as String? ?? 'group',
      allowOneOnOneUpgrade: json['allowOneOnOneUpgrade'] == true,
      oneOnOneUpgradeAmount:
          (json['oneOnOneUpgradeAmount'] as num?)?.toInt() ?? 0,
      allowExtraLessons: json['allowExtraLessons'] != false,
      maxExtraLessonsPerWeek:
          (json['maxExtraLessonsPerWeek'] as num?)?.toInt() ?? 3,
    );
  }

  static TeacherApplicationItem applicationFromJson(Map<String, dynamic> json) {
    final details = json['appliedSubjectDetails'];
    final detailNames = details is List
        ? details
              .whereType<Map<String, dynamic>>()
              .map((d) => (d['name'] as String? ?? '').trim())
              .where((name) => name.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final subjectNames = detailNames.isNotEmpty
        ? detailNames
        : _stringList(json['appliedSubjects']);

    return TeacherApplicationItem(
      id: json['id']?.toString() ?? '',
      orgId: json['orgId']?.toString() ?? '',
      orgName: json['orgName'] as String? ?? 'Academy',
      orgSlug: json['orgSlug'] as String? ?? '',
      orgLogoUrl: json['orgLogoUrl'] as String?,
      orgCountry: json['orgCountry'] as String?,
      appliedSubjectNames: subjectNames,
      status: json['status'] as String? ?? 'pending_review',
      rejectionReason: json['rejectionReason'] as String?,
      coverLetter: json['coverLetter'] as String?,
      qualifications: json['qualifications'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList(growable: false);
  }
}
