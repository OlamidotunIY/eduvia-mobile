/// Earned award, certificate, or teaching accomplishment on an educator profile.
class TeacherAccomplishment {
  const TeacherAccomplishment({
    required this.title,
    this.issuer,
    this.year,
  });

  final String title;
  final String? issuer;
  final String? year;

  TeacherAccomplishment copyWith({
    String? title,
    String? issuer,
    String? year,
  }) {
    return TeacherAccomplishment(
      title: title ?? this.title,
      issuer: issuer ?? this.issuer,
      year: year ?? this.year,
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        if (issuer != null && issuer!.trim().isNotEmpty) 'issuer': issuer!.trim(),
        if (year != null && year!.trim().isNotEmpty) 'year': year!.trim(),
      };
}

/// Verified career performance metrics returned by `GET /users/me/teacher-profile`.
class TeacherCareerStats {
  const TeacherCareerStats({
    this.completedLessonsCount = 0,
    this.teachingHours = 0,
    this.studentsTaughtCount = 0,
    this.academiesCount = 0,
    this.reportsSubmittedCount = 0,
    this.averageRating,
  });

  final int completedLessonsCount;
  final num teachingHours;
  final int studentsTaughtCount;
  final int academiesCount;
  final int reportsSubmittedCount;
  final num? averageRating;
}

/// Academy membership entry returned by `GET /users/me/teacher-profile`.
class TeacherAffiliation {
  const TeacherAffiliation({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
    this.country,
    required this.role,
  });

  final String id;
  final String name;
  final String slug;
  final String? logoUrl;
  final String? country;
  final String role;
}

/// Educator portfolio backed by `GET /users/me/teacher-profile` & `PATCH /users/me/teacher-profile`.
class TeacherPortfolio {
  const TeacherPortfolio({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    this.avatarUrl,
    this.headline,
    this.bio,
    this.qualification,
    this.yearOfExperience,
    this.subjects = const [],
    this.accomplishments = const [],
    this.careerStats = const TeacherCareerStats(),
    this.affiliations = const [],
    this.memberSince,
  });

  final String userId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String? avatarUrl;
  final String? headline;
  final String? bio;
  final String? qualification;
  final int? yearOfExperience;
  final List<String> subjects;
  final List<TeacherAccomplishment> accomplishments;
  final TeacherCareerStats careerStats;
  final List<TeacherAffiliation> affiliations;
  final DateTime? memberSince;

  TeacherPortfolio copyWith({
    String? headline,
    String? bio,
    String? qualification,
    int? yearOfExperience,
    bool clearYears = false,
    List<String>? subjects,
    List<TeacherAccomplishment>? accomplishments,
  }) {
    return TeacherPortfolio(
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      avatarUrl: avatarUrl,
      headline: headline ?? this.headline,
      bio: bio ?? this.bio,
      qualification: qualification ?? this.qualification,
      yearOfExperience:
          clearYears ? null : (yearOfExperience ?? this.yearOfExperience),
      subjects: subjects ?? this.subjects,
      accomplishments: accomplishments ?? this.accomplishments,
      careerStats: careerStats,
      affiliations: affiliations,
      memberSince: memberSince,
    );
  }
}
