class SavingsTransaction {
  final String id;
  final num amount;
  final String type; // DEPOSIT | WITHDRAWAL | INTEREST
  final String? note;
  final DateTime createdAt;

  const SavingsTransaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.createdAt,
    this.note,
  });

  bool get isCredit => type != 'WITHDRAWAL';

  factory SavingsTransaction.fromJson(Map<String, dynamic> j) => SavingsTransaction(
        id: (j['id'] ?? '') as String,
        amount: (j['amount'] ?? 0) as num,
        type: (j['type'] ?? 'DEPOSIT') as String,
        note: j['note'] as String?,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? DateTime.now(),
      );
}

class GoalProperty {
  final String id;
  final String slug;
  final String title;
  final num price;
  const GoalProperty({required this.id, required this.slug, required this.title, required this.price});

  factory GoalProperty.fromJson(Map<String, dynamic> j) => GoalProperty(
        id: j['id'] as String,
        slug: (j['slug'] ?? '') as String,
        title: (j['title'] ?? '') as String,
        price: (j['price'] ?? 0) as num,
      );
}

class SavingsGoal {
  final String id;
  final String title;
  final num targetAmount;
  final num savedAmount;
  final num remaining;
  final double progress; // 0..1
  final DateTime? targetDate;
  final int? monthsLeft;
  final num? suggestedMonthly;
  final double interestRate;
  final num projectedValue;
  final num? autoSaveAmount;
  final String? autoSaveFrequency;
  final bool roundUpEnabled;
  final String status; // ACTIVE | COMPLETED | PAUSED
  final GoalProperty? property;
  final List<SavingsTransaction> transactions;

  const SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.remaining,
    required this.progress,
    required this.interestRate,
    required this.projectedValue,
    required this.status,
    this.targetDate,
    this.monthsLeft,
    this.suggestedMonthly,
    this.autoSaveAmount,
    this.autoSaveFrequency,
    this.roundUpEnabled = false,
    this.property,
    this.transactions = const [],
  });

  factory SavingsGoal.fromJson(Map<String, dynamic> j) => SavingsGoal(
        id: j['id'] as String,
        title: (j['title'] ?? '') as String,
        targetAmount: (j['targetAmount'] ?? 0) as num,
        savedAmount: (j['savedAmount'] ?? 0) as num,
        remaining: (j['remaining'] ?? 0) as num,
        progress: ((j['progress'] ?? 0) as num).toDouble(),
        targetDate: DateTime.tryParse((j['targetDate'] ?? '') as String? ?? ''),
        monthsLeft: j['monthsLeft'] as int?,
        suggestedMonthly: j['suggestedMonthly'] as num?,
        interestRate: ((j['interestRate'] ?? 5) as num).toDouble(),
        projectedValue: (j['projectedValue'] ?? 0) as num,
        autoSaveAmount: j['autoSaveAmount'] as num?,
        autoSaveFrequency: j['autoSaveFrequency'] as String?,
        roundUpEnabled: (j['roundUpEnabled'] ?? false) as bool,
        status: (j['status'] ?? 'ACTIVE') as String,
        property: j['property'] is Map<String, dynamic>
            ? GoalProperty.fromJson(j['property'] as Map<String, dynamic>)
            : null,
        transactions: (j['transactions'] as List?)
                ?.map((e) => SavingsTransaction.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

class SavingsSummary {
  final num totalSaved;
  final num totalTarget;
  final num projectedTotal;
  final num estimatedEarnings;
  final int activeGoals;
  final int completedGoals;
  final num savedThisMonth;
  final List<SavingsGoal> goals;

  const SavingsSummary({
    required this.totalSaved,
    required this.totalTarget,
    required this.projectedTotal,
    required this.estimatedEarnings,
    required this.activeGoals,
    required this.completedGoals,
    required this.savedThisMonth,
    required this.goals,
  });

  factory SavingsSummary.fromJson(Map<String, dynamic> j) => SavingsSummary(
        totalSaved: (j['totalSaved'] ?? 0) as num,
        totalTarget: (j['totalTarget'] ?? 0) as num,
        projectedTotal: (j['projectedTotal'] ?? 0) as num,
        estimatedEarnings: (j['estimatedEarnings'] ?? 0) as num,
        activeGoals: (j['activeGoals'] ?? 0) as int,
        completedGoals: (j['completedGoals'] ?? 0) as int,
        savedThisMonth: (j['savedThisMonth'] ?? 0) as num,
        goals: (j['goals'] as List?)
                ?.map((e) => SavingsGoal.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}
