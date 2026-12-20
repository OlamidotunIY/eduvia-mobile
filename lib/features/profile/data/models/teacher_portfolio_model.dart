import 'package:eduvia_mobile/features/profile/domain/entities/teacher_portfolio.dart';

class TeacherPortfolioModel extends TeacherPortfolio {
  const TeacherPortfolioModel({
    required super.userId,
    required super.firstName,
    required super.lastName,
    required super.fullName,
    super.avatarUrl,
    super.headline,
    super.bio,
    super.qualification,
    super.yearOfExperience,
    super.subjects,
    super.accomplishments,
    super.careerStats,
    super.affiliations,
    super.memberSince,
  });

  factory TeacherPortfolioModel.fromJson(Map<String, dynamic> json) {
    final statsJson =
        (json['careerStats'] as Map?)?.cast<String, dynamic>() ?? const {};

    final subjectsRaw = json['subjects'];
    final subjects = subjectsRaw is List
        ? subjectsRaw
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList(growable: false)
        : const <String>[];

    final accomplishmentsRaw = json['accomplishments'];
    final accomplishments = accomplishmentsRaw is List
        ? accomplishmentsRaw
            .whereType<Map>()
            .map((m) {
              final map = m.cast<String, dynamic>();
              return TeacherAccomplishment(
                title: map['title']?.toString() ?? '',
                issuer: map['issuer']?.toString(),
                year: map['year']?.toString(),
              );
            })
            .where((a) => a.title.trim().isNotEmpty)
            .toList(growable: false)
        : const <TeacherAccomplishment>[];

    final affiliationsRaw = json['affiliations'];
    final affiliations = affiliationsRaw is List
        ? affiliationsRaw
            .whereType<Map>()
            .map((m) {
              final map = m.cast<String, dynamic>();
              return TeacherAffiliation(
                id: map['id']?.toString() ?? '',
                name: map['name']?.toString() ?? '',
                slug: map['slug']?.toString() ?? '',
                logoUrl: map['logoUrl']?.toString(),
                country: map['country']?.toString(),
                role: map['role']?.toString() ?? '',
              );
            })
            .where((a) => a.id.isNotEmpty)
            .toList(growable: false)
        : const <TeacherAffiliation>[];

    return TeacherPortfolioModel(
      userId: json['userId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
      headline: json['headline']?.toString(),
      bio: json['bio']?.toString(),
      qualification: json['qualification']?.toString(),
      yearOfExperience: (json['yearOfExperience'] as num?)?.toInt(),
      subjects: subjects,
      accomplishments: accomplishments,
      careerStats: TeacherCareerStats(
        completedLessonsCount:
            (statsJson['completedLessonsCount'] as num?)?.toInt() ?? 0,
        teachingHours: (statsJson['teachingHours'] as num?) ?? 0,
        studentsTaughtCount:
            (statsJson['studentsTaughtCount'] as num?)?.toInt() ?? 0,
        academiesCount: (statsJson['academiesCount'] as num?)?.toInt() ?? 0,
        reportsSubmittedCount:
            (statsJson['reportsSubmittedCount'] as num?)?.toInt() ?? 0,
        averageRating: statsJson['averageRating'] as num?,
      ),
      affiliations: affiliations,
      memberSince: json['memberSince'] != null
          ? DateTime.tryParse(json['memberSince'].toString())
          : null,
    );
  }
}
