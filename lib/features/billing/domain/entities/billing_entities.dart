import 'dart:math' as math;

class SavedPaymentMethod {
  const SavedPaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expMonth,
    required this.expYear,
    this.funding,
    this.country,
    this.cardholderName,
    this.isDefault = false,
  });

  final String id;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;
  final String? funding;
  final String? country;
  final String? cardholderName;
  final bool isDefault;

  factory SavedPaymentMethod.fromJson(Map<String, dynamic> json) {
    return SavedPaymentMethod(
      id: json['id']?.toString() ?? '',
      brand: json['brand']?.toString() ?? 'card',
      last4: json['last4']?.toString() ?? '0000',
      expMonth: (json['expMonth'] as num?)?.toInt() ?? 1,
      expYear: (json['expYear'] as num?)?.toInt() ?? 2030,
      funding: json['funding']?.toString(),
      country: json['country']?.toString(),
      cardholderName: json['cardholderName']?.toString(),
      isDefault: json['isDefault'] == true,
    );
  }

  String get displayBrand {
    return switch (brand.toLowerCase()) {
      'visa' => 'Visa',
      'mastercard' => 'Mastercard',
      'amex' => 'American Express',
      'discover' => 'Discover',
      'verve' => 'Verve',
      _ => brand.toUpperCase(),
    };
  }

  String get expiryLabel {
    final mm = expMonth.toString().padLeft(2, '0');
    final yy = (expYear % 100).toString().padLeft(2, '0');
    return '$mm/$yy';
  }
}

class PaymentMethodsSnapshot {
  const PaymentMethodsSnapshot({
    this.defaultPaymentMethodId,
    this.paymentMethods = const [],
  });

  final String? defaultPaymentMethodId;
  final List<SavedPaymentMethod> paymentMethods;

  factory PaymentMethodsSnapshot.fromJson(Map<String, dynamic> json) {
    final raw = json['paymentMethods'];
    final items = raw is List
        ? raw
              .whereType<Map>()
              .map((m) => SavedPaymentMethod.fromJson(m.cast<String, dynamic>()))
              .where((m) => m.id.isNotEmpty)
              .toList(growable: false)
        : const <SavedPaymentMethod>[];
    return PaymentMethodsSnapshot(
      defaultPaymentMethodId: json['defaultPaymentMethodId']?.toString(),
      paymentMethods: items,
    );
  }
}

class SetupIntentTicket {
  const SetupIntentTicket({
    required this.setupIntentId,
    required this.clientSecret,
    required this.customerId,
  });

  final String setupIntentId;
  final String clientSecret;
  final String customerId;

  factory SetupIntentTicket.fromJson(Map<String, dynamic> json) {
    return SetupIntentTicket(
      setupIntentId: json['setupIntentId']?.toString() ?? '',
      clientSecret: json['clientSecret']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
    );
  }
}

class ParentChildProfile {
  const ParentChildProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.gradeLevel,
    this.dateOfBirth,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? gradeLevel;
  final String? dateOfBirth;

  String get fullName => '$firstName $lastName'.trim();

  factory ParentChildProfile.fromJson(Map<String, dynamic> json) {
    return ParentChildProfile(
      id: json['id']?.toString() ?? json['studentId']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString(),
      gradeLevel: json['gradeLevel']?.toString(),
      dateOfBirth: json['dateOfBirth']?.toString(),
    );
  }
}

class TuitionPlanDiscount {
  const TuitionPlanDiscount({
    required this.id,
    this.code,
    required this.type,
    required this.amount,
    this.currency,
  });

  final String id;
  final String? code;
  final String type;
  final int amount;
  final String? currency;

  factory TuitionPlanDiscount.fromJson(Map<String, dynamic> json) {
    return TuitionPlanDiscount(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString(),
      type: json['type']?.toString() ?? 'percentage',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      currency: json['currency']?.toString(),
    );
  }
}

class TuitionPlanOption {
  const TuitionPlanOption({
    required this.id,
    required this.name,
    this.description,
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
    this.subjectId,
    this.appliesToAllSubjects = false,
    this.subjectIds = const [],
    this.discounts = const [],
    this.isInviteOffer = false,
    this.isFree = false,
  });

  final String id;
  final String name;
  final String? description;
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
  final String? subjectId;
  final bool appliesToAllSubjects;
  final List<String> subjectIds;
  final List<TuitionPlanDiscount> discounts;
  final bool isInviteOffer;
  final bool isFree;

  factory TuitionPlanOption.fromJson(Map<String, dynamic> json) {
    final rawSubjIds = json['subjectIds'];
    final subjIds = rawSubjIds is List
        ? rawSubjIds.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawDiscounts = json['discounts'];
    final discounts = rawDiscounts is List
        ? rawDiscounts
              .whereType<Map>()
              .map((d) => TuitionPlanDiscount.fromJson(d.cast<String, dynamic>()))
              .toList(growable: false)
        : const <TuitionPlanDiscount>[];

    final price = (json['priceAmount'] as num?)?.toInt() ?? 0;

    return TuitionPlanOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Tuition plan',
      description: json['description']?.toString(),
      priceAmount: price,
      currency: (json['currency']?.toString() ?? 'USD').toUpperCase(),
      billingInterval: json['billingInterval']?.toString() ?? 'monthly',
      lessonsPerWeek: math.max(1, (json['lessonsPerWeek'] as num?)?.toInt() ?? 2),
      lessonsPerInterval:
          math.max(1, (json['lessonsPerInterval'] as num?)?.toInt() ?? 8),
      defaultFormat: json['defaultFormat']?.toString() ?? 'group',
      allowOneOnOneUpgrade: json['allowOneOnOneUpgrade'] == true,
      oneOnOneUpgradeAmount:
          (json['oneOnOneUpgradeAmount'] as num?)?.toInt() ?? 0,
      allowExtraLessons: json['allowExtraLessons'] != false,
      maxExtraLessonsPerWeek:
          (json['maxExtraLessonsPerWeek'] as num?)?.toInt() ?? 3,
      subjectId: json['subjectId']?.toString(),
      appliesToAllSubjects: json['appliesToAllSubjects'] == true,
      subjectIds: subjIds,
      discounts: discounts,
      isFree: price <= 0,
    );
  }
}

class ComputedTuitionBreakdown {
  const ComputedTuitionBreakdown({
    required this.basePriceMinor,
    required this.extraLessonsCostMinor,
    required this.formatUpgradeCostMinor,
    required this.discountAmountMinor,
    required this.totalPriceMinor,
    required this.totalLessonsPerWeek,
    required this.totalLessonsPerInterval,
    required this.currency,
  });

  final int basePriceMinor;
  final int extraLessonsCostMinor;
  final int formatUpgradeCostMinor;
  final int discountAmountMinor;
  final int totalPriceMinor;
  final int totalLessonsPerWeek;
  final int totalLessonsPerInterval;
  final String currency;
}

ComputedTuitionBreakdown computeTuitionBreakdown({
  required TuitionPlanOption plan,
  int extraLessonsPerWeek = 0,
  String? selectedFormat,
  String? discountCode,
}) {
  if (plan.isFree || plan.priceAmount <= 0) {
    return ComputedTuitionBreakdown(
      basePriceMinor: 0,
      extraLessonsCostMinor: 0,
      formatUpgradeCostMinor: 0,
      discountAmountMinor: 0,
      totalPriceMinor: 0,
      totalLessonsPerWeek: plan.lessonsPerWeek,
      totalLessonsPerInterval: plan.lessonsPerInterval,
      currency: plan.currency,
    );
  }

  final weeks = switch (plan.billingInterval) {
    'quarterly' => 12,
    'annually' => 48,
    _ => 4,
  };
  final clampedExtra = plan.allowExtraLessons
      ? extraLessonsPerWeek.clamp(0, plan.maxExtraLessonsPerWeek)
      : 0;
  final basePerInterval = plan.lessonsPerWeek * weeks;
  final extraPerInterval = clampedExtra * weeks;
  final totalPerWeek = plan.lessonsPerWeek + clampedExtra;
  final totalPerInterval = basePerInterval + extraPerInterval;

  final exactPerLesson = basePerInterval > 0
      ? plan.priceAmount / basePerInterval
      : plan.priceAmount.toDouble();
  final extraCost = extraPerInterval > 0
      ? (exactPerLesson * extraPerInterval).round()
      : 0;
  final format = selectedFormat ?? plan.defaultFormat;
  final upgradeCost =
      format == 'one_on_one' &&
          plan.defaultFormat != 'one_on_one' &&
          plan.allowOneOnOneUpgrade
      ? math.max(0, plan.oneOnOneUpgradeAmount)
      : 0;

  final subtotal = plan.priceAmount + extraCost + upgradeCost;
  var discountMinor = 0;
  final trimmedCode = discountCode?.trim().toLowerCase() ?? '';
  if (trimmedCode.isNotEmpty) {
    for (final d in plan.discounts) {
      if ((d.code ?? '').trim().toLowerCase() == trimmedCode) {
        discountMinor = d.type == 'percentage'
            ? ((subtotal * d.amount) / 100).round()
            : math.min(subtotal, d.amount);
        break;
      }
    }
  }

  final total = math.max(0, subtotal - discountMinor);

  return ComputedTuitionBreakdown(
    basePriceMinor: plan.priceAmount,
    extraLessonsCostMinor: extraCost,
    formatUpgradeCostMinor: upgradeCost,
    discountAmountMinor: discountMinor,
    totalPriceMinor: total,
    totalLessonsPerWeek: totalPerWeek,
    totalLessonsPerInterval: totalPerInterval,
    currency: plan.currency,
  );
}

class ChildPlanSelection {
  const ChildPlanSelection({
    required this.child,
    required this.plan,
    this.extraLessonsPerWeek = 0,
    String? selectedFormat,
    this.discountCode = '',
    this.subjectId,
  }) : selectedFormat = selectedFormat ?? 'group';

  final ParentChildProfile child;
  final TuitionPlanOption plan;
  final int extraLessonsPerWeek;
  final String selectedFormat;
  final String discountCode;
  final String? subjectId;

  ComputedTuitionBreakdown get breakdown => computeTuitionBreakdown(
    plan: plan,
    extraLessonsPerWeek: extraLessonsPerWeek,
    selectedFormat: selectedFormat,
    discountCode: discountCode,
  );

  ChildPlanSelection copyWith({
    TuitionPlanOption? plan,
    int? extraLessonsPerWeek,
    String? selectedFormat,
    String? discountCode,
    String? subjectId,
  }) {
    return ChildPlanSelection(
      child: child,
      plan: plan ?? this.plan,
      extraLessonsPerWeek: extraLessonsPerWeek ?? this.extraLessonsPerWeek,
      selectedFormat: selectedFormat ?? this.selectedFormat,
      discountCode: discountCode ?? this.discountCode,
      subjectId: subjectId ?? this.subjectId,
    );
  }
}

class ParentSubscriptionRecord {
  const ParentSubscriptionRecord({
    required this.id,
    required this.orgId,
    required this.planId,
    required this.studentId,
    required this.subjectId,
    required this.status,
    required this.effectivePriceAmount,
    required this.currency,
    required this.selectedFormat,
    required this.totalLessonsPerWeek,
    this.cancelAtPeriodEnd = false,
    this.currentPeriodEnd,
  });

  final String id;
  final String orgId;
  final String planId;
  final String studentId;
  final String subjectId;
  final String status;
  final int effectivePriceAmount;
  final String currency;
  final String selectedFormat;
  final int totalLessonsPerWeek;
  final bool cancelAtPeriodEnd;
  final DateTime? currentPeriodEnd;

  factory ParentSubscriptionRecord.fromJson(Map<String, dynamic> json) {
    return ParentSubscriptionRecord(
      id: json['id']?.toString() ?? '',
      orgId: json['orgId']?.toString() ?? '',
      planId: json['planId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      subjectId: json['subjectId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      effectivePriceAmount:
          (json['effectivePriceAmount'] as num?)?.toInt() ?? 0,
      currency: (json['currency']?.toString() ?? 'USD').toUpperCase(),
      selectedFormat: json['selectedFormat']?.toString() ?? 'group',
      totalLessonsPerWeek: (json['totalLessonsPerWeek'] as num?)?.toInt() ?? 2,
      cancelAtPeriodEnd: json['cancelAtPeriodEnd'] == true,
      currentPeriodEnd: DateTime.tryParse(
        json['currentPeriodEnd']?.toString() ?? '',
      ),
    );
  }
}

class BillingInvoiceRecord {
  const BillingInvoiceRecord({
    required this.id,
    required this.invoiceNumber,
    required this.amountMajor,
    required this.currency,
    required this.dateLabel,
    required this.status,
    this.hostedInvoiceUrl,
    this.invoicePdfUrl,
  });

  final String id;
  final String invoiceNumber;
  final double amountMajor;
  final String currency;
  final String dateLabel;
  final String status;
  final String? hostedInvoiceUrl;
  final String? invoicePdfUrl;

  factory BillingInvoiceRecord.fromJson(Map<String, dynamic> json) {
    final totalMinor = (json['total'] as num?)?.toDouble();
    final amountPaidMinor = (json['amountPaid'] as num?)?.toDouble();
    final rawAmount = (json['amount'] as num?)?.toDouble();
    final amount =
        rawAmount ??
        ((amountPaidMinor ?? totalMinor ?? 0) / 100.0);

    return BillingInvoiceRecord(
      id: json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'INV',
      amountMajor: amount,
      currency: (json['currency']?.toString() ?? 'USD').toUpperCase(),
      dateLabel:
          json['date']?.toString() ??
          json['createdAt']?.toString() ??
          '',
      status: json['status']?.toString() ?? 'paid',
      hostedInvoiceUrl: json['hostedInvoiceUrl']?.toString(),
      invoicePdfUrl: json['invoicePdfUrl']?.toString(),
    );
  }
}

class OrgBillingAccountSummary {
  const OrgBillingAccountSummary({
    required this.orgId,
    required this.planTier,
    required this.billingModel,
    required this.defaultCurrency,
    this.connectChargesEnabled = false,
    this.connectPayoutsEnabled = false,
    this.cancelAtPeriodEnd = false,
    this.currentPeriodEnd,
  });

  final String orgId;
  final String planTier;
  final String billingModel;
  final String defaultCurrency;
  final bool connectChargesEnabled;
  final bool connectPayoutsEnabled;
  final bool cancelAtPeriodEnd;
  final DateTime? currentPeriodEnd;

  factory OrgBillingAccountSummary.fromJson(Map<String, dynamic> json) {
    return OrgBillingAccountSummary(
      orgId: json['orgId']?.toString() ?? '',
      planTier: json['planTier']?.toString() ?? 'free',
      billingModel: json['billingModel']?.toString() ?? 'marketplace',
      defaultCurrency:
          (json['defaultCurrency']?.toString() ?? 'USD').toUpperCase(),
      connectChargesEnabled: json['connectChargesEnabled'] == true,
      connectPayoutsEnabled: json['connectPayoutsEnabled'] == true,
      cancelAtPeriodEnd: json['cancelAtPeriodEnd'] == true,
      currentPeriodEnd: DateTime.tryParse(
        json['currentPeriodEnd']?.toString() ?? '',
      ),
    );
  }
}

class PlatformPlanTierSummary {
  const PlatformPlanTierSummary({
    required this.planTier,
    required this.name,
    this.tagline,
    this.monthlyPriceUsd,
    this.yearlyPriceUsd,
    this.yearlyDiscountPercent = 0,
    this.monthlyAiTokenLimit = 10000,
    this.marketplaceFeePercent = 30,
    this.directInviteFeePercent = 10,
    this.popular = false,
    this.features = const [],
  });

  final String planTier;
  final String name;
  final String? tagline;
  final int? monthlyPriceUsd;
  final int? yearlyPriceUsd;
  final int yearlyDiscountPercent;
  final int monthlyAiTokenLimit;
  final double marketplaceFeePercent;
  final double directInviteFeePercent;
  final bool popular;
  final List<String> features;

  factory PlatformPlanTierSummary.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    return PlatformPlanTierSummary(
      planTier: json['planTier']?.toString() ?? 'free',
      name: json['name']?.toString() ?? 'Plan',
      tagline: json['tagline']?.toString(),
      monthlyPriceUsd: (json['monthlyPriceUsd'] as num?)?.toInt(),
      yearlyPriceUsd: (json['yearlyPriceUsd'] as num?)?.toInt(),
      yearlyDiscountPercent:
          (json['yearlyDiscountPercent'] as num?)?.toInt() ?? 0,
      monthlyAiTokenLimit:
          (json['monthlyAiTokenLimit'] as num?)?.toInt() ?? 10000,
      marketplaceFeePercent:
          (json['marketplaceFeePercent'] as num?)?.toDouble() ?? 30,
      directInviteFeePercent:
          (json['directInviteFeePercent'] as num?)?.toDouble() ?? 10,
      popular: json['popular'] == true,
      features: rawFeatures is List
          ? rawFeatures.whereType<String>().toList(growable: false)
          : const [],
    );
  }
}

class BatchCheckoutLineResult {
  const BatchCheckoutLineResult({
    required this.studentId,
    required this.planId,
    required this.planName,
    required this.subscriptionId,
    required this.stripeSubscriptionId,
    required this.totalPriceMinor,
    required this.currency,
    required this.status,
    required this.requiresAction,
    required this.clientSecret,
  });

  final String studentId;
  final String planId;
  final String planName;
  final String subscriptionId;
  final String stripeSubscriptionId;
  final int totalPriceMinor;
  final String currency;
  final String status;
  final bool requiresAction;
  final String clientSecret;

  factory BatchCheckoutLineResult.fromJson(Map<String, dynamic> json) {
    return BatchCheckoutLineResult(
      studentId: json['studentId']?.toString() ?? '',
      planId: json['planId']?.toString() ?? '',
      planName: json['planName']?.toString() ?? 'Tuition Plan',
      subscriptionId: json['subscriptionId']?.toString() ?? '',
      stripeSubscriptionId: json['stripeSubscriptionId']?.toString() ?? '',
      totalPriceMinor:
          (json['totalPriceMinor'] as num?)?.toInt() ??
          (json['amountDue'] as num?)?.toInt() ??
          0,
      currency: (json['currency']?.toString() ?? 'USD').toUpperCase(),
      status: json['status']?.toString() ?? 'past_due',
      requiresAction: json['requiresAction'] == true,
      clientSecret: json['clientSecret']?.toString() ?? '',
    );
  }
}

class BatchCheckoutResponse {
  const BatchCheckoutResponse({
    required this.currency,
    required this.totalAmountMinor,
    required this.allPaid,
    required this.items,
  });

  final String currency;
  final int totalAmountMinor;
  final bool allPaid;
  final List<BatchCheckoutLineResult> items;

  factory BatchCheckoutResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return BatchCheckoutResponse(
      currency: (json['currency']?.toString() ?? 'USD').toUpperCase(),
      totalAmountMinor: (json['totalAmountMinor'] as num?)?.toInt() ?? 0,
      allPaid: json['allPaid'] == true,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (i) => BatchCheckoutLineResult.fromJson(
                    i.cast<String, dynamic>(),
                  ),
                )
                .toList(growable: false)
          : const [],
    );
  }
}
