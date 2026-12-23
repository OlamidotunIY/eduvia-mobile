class MarketplaceSubject {
  const MarketplaceSubject({
    required this.id,
    required this.name,
    this.description,
  });

  final String id;
  final String name;
  final String? description;
}

class MarketplaceStartingPrice {
  const MarketplaceStartingPrice({
    required this.amount,
    required this.currency,
    required this.billingInterval,
    required this.lessonsPerInterval,
  });

  final int amount;
  final String currency;
  final String billingInterval;
  final int lessonsPerInterval;
}

class MarketplaceOrganization {
  const MarketplaceOrganization({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.logoUrl,
    this.coverImageUrl,
    this.websiteUrl,
    required this.country,
    this.supportedCountries = const [],
    this.timezone = 'UTC',
    this.acceptingTeachers = false,
    this.acceptingTeachersFor = const [],
    this.subjects = const [],
    this.teacherCount = 0,
    this.studentCount = 0,
    this.activePlansCount = 0,
    this.startingPrice,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? websiteUrl;
  final String country;
  final List<String> supportedCountries;
  final String timezone;
  final bool acceptingTeachers;
  final List<String> acceptingTeachersFor;
  final List<MarketplaceSubject> subjects;
  final int teacherCount;
  final int studentCount;
  final int activePlansCount;
  final MarketplaceStartingPrice? startingPrice;

  String get plainDescription {
    final raw = description;
    if (raw == null || raw.trim().isEmpty) {
      if (subjects.isNotEmpty) {
        final preview = subjects.take(3).map((s) => s.name).join(', ');
        return 'Live tutoring across $preview.';
      }
      return 'Live interactive classrooms, structured feedback, and progress updates.';
    }
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool get hasPlans => activePlansCount > 0 || startingPrice != null;

  bool matchesSearch(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    if (name.toLowerCase().contains(needle)) return true;
    if (slug.toLowerCase().contains(needle)) return true;
    if (country.toLowerCase().contains(needle)) return true;
    if (plainDescription.toLowerCase().contains(needle)) return true;
    if (subjects.any((s) => s.name.toLowerCase().contains(needle))) return true;
    return false;
  }

  bool matchesCategory(List<String> categorySubjectNames) {
    if (categorySubjectNames.isEmpty) return true;
    final lowerNames = categorySubjectNames
        .map((n) => n.trim().toLowerCase())
        .where((n) => n.isNotEmpty)
        .toList(growable: false);
    if (lowerNames.isEmpty) return true;

    final matchesSubject = subjects.any((subject) {
      final subjName = subject.name.toLowerCase();
      return lowerNames.any(
        (cat) => subjName.contains(cat) || cat.contains(subjName),
      );
    });
    if (matchesSubject) return true;

    final desc = plainDescription.toLowerCase();
    return lowerNames.any((cat) => desc.contains(cat));
  }
}

class MarketplacePlan {
  const MarketplacePlan({
    required this.id,
    required this.name,
    this.description,
    this.subjectId,
    this.appliesToAllSubjects = false,
    this.subjectIds = const [],
    required this.subjectName,
    required this.priceAmount,
    required this.currency,
    required this.billingInterval,
    required this.lessonsPerWeek,
    required this.lessonsPerInterval,
    required this.defaultFormat,
    this.allowOneOnOneUpgrade = false,
    this.oneOnOneUpgradeAmount = 0,
    this.allowExtraLessons = true,
    this.maxExtraLessonsPerWeek = 3,
  });

  final String id;
  final String name;
  final String? description;
  final String? subjectId;
  final bool appliesToAllSubjects;
  final List<String> subjectIds;
  final String subjectName;
  final int priceAmount;
  final String currency;
  final String billingInterval;
  final int lessonsPerWeek;
  final int lessonsPerInterval;
  final String defaultFormat;
  final bool allowOneOnOneUpgrade;
  final int oneOnOneUpgradeAmount;
  final bool allowExtraLessons;
  final int maxExtraLessonsPerWeek;
}

class MarketplaceFaq {
  const MarketplaceFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

class MarketplaceOrganizationDetail {
  const MarketplaceOrganizationDetail({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.logoUrl,
    this.coverImageUrl,
    this.websiteUrl,
    required this.country,
    this.acceptingTeachers = false,
    this.acceptingTeachersFor = const [],
    this.subjects = const [],
    this.plans = const [],
    this.faqs = const [],
    this.teacherCount = 0,
    this.studentCount = 0,
    this.activeClassroomCount = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? logoUrl;
  final String? coverImageUrl;
  final String? websiteUrl;
  final String country;
  final bool acceptingTeachers;
  final List<String> acceptingTeachersFor;
  final List<MarketplaceSubject> subjects;
  final List<MarketplacePlan> plans;
  final List<MarketplaceFaq> faqs;
  final int teacherCount;
  final int studentCount;
  final int activeClassroomCount;

  String get plainDescription {
    final raw = description;
    if (raw == null || raw.trim().isEmpty) {
      return 'Live interactive classrooms, structured feedback, and progress updates.';
    }
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}

class PlatformSubjectCategoryGroup {
  const PlatformSubjectCategoryGroup({
    required this.category,
    required this.subjectNames,
  });

  final String category;
  final List<String> subjectNames;
}

class MarketplaceCatalogData {
  const MarketplaceCatalogData({
    required this.organizations,
    required this.categories,
  });

  final List<MarketplaceOrganization> organizations;
  final List<PlatformSubjectCategoryGroup> categories;
}

class TeacherApplicationItem {
  const TeacherApplicationItem({
    required this.id,
    required this.orgId,
    required this.orgName,
    required this.orgSlug,
    this.orgLogoUrl,
    this.orgCountry,
    required this.appliedSubjectNames,
    required this.status,
    this.rejectionReason,
    this.coverLetter,
    this.qualifications,
    required this.createdAt,
  });

  final String id;
  final String orgId;
  final String orgName;
  final String orgSlug;
  final String? orgLogoUrl;
  final String? orgCountry;
  final List<String> appliedSubjectNames;
  final String status;
  final String? rejectionReason;
  final String? coverLetter;
  final String? qualifications;
  final DateTime createdAt;

  bool get isApproved => status.toLowerCase() == 'approved';

  bool get isRejected {
    final lower = status.toLowerCase();
    return lower == 'rejected' || lower == 'declined';
  }

  bool get isPending => !isApproved && !isRejected;
}
