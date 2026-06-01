import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../domain/savings_models.dart';

class SavingsRepository {
  SavingsRepository(this._dio);
  final Dio _dio;

  Future<SavingsSummary> summary() async {
    if (AppConfig.useMockData) return _MockStore.instance.summary();
    final res = await _dio.get('/savings/summary');
    return SavingsSummary.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<SavingsGoal> goal(String id) async {
    if (AppConfig.useMockData) return _MockStore.instance.goal(id);
    final res = await _dio.get('/savings/goals/$id');
    return SavingsGoal.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<SavingsGoal> createGoal({
    required String title,
    num? targetAmount,
    String? propertyId,
    String? propertyTitle,
    num? propertyPrice,
    DateTime? targetDate,
    num? autoSaveAmount,
    String? autoSaveFrequency,
    bool roundUpEnabled = false,
  }) async {
    if (AppConfig.useMockData) {
      return _MockStore.instance.create(
        title: title,
        targetAmount: targetAmount,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        propertyPrice: propertyPrice,
        targetDate: targetDate,
        autoSaveAmount: autoSaveAmount,
        autoSaveFrequency: autoSaveFrequency,
        roundUpEnabled: roundUpEnabled,
      );
    }
    final res = await _dio.post('/savings/goals', data: {
      'title': title,
      if (targetAmount != null) 'targetAmount': targetAmount,
      if (propertyId != null) 'propertyId': propertyId,
      if (targetDate != null) 'targetDate': targetDate.toIso8601String(),
      if (autoSaveAmount != null) 'autoSaveAmount': autoSaveAmount,
      if (autoSaveFrequency != null) 'autoSaveFrequency': autoSaveFrequency,
      'roundUpEnabled': roundUpEnabled,
    });
    return SavingsGoal.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<SavingsGoal> deposit(String id, num amount, {String? note}) async {
    if (AppConfig.useMockData) return _MockStore.instance.deposit(id, amount, note);
    final res = await _dio.post('/savings/goals/$id/deposit', data: {'amount': amount, 'note': note});
    return SavingsGoal.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<SavingsGoal> withdraw(String id, num amount) async {
    if (AppConfig.useMockData) return _MockStore.instance.withdraw(id, amount);
    final res = await _dio.post('/savings/goals/$id/withdraw', data: {'amount': amount});
    return SavingsGoal.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteGoal(String id) async {
    if (AppConfig.useMockData) {
      _MockStore.instance.delete(id);
      return;
    }
    await _dio.delete('/savings/goals/$id');
  }
}

/// In-memory store so the mock experience feels real (deposits + new goals stick
/// for the session).
class _MockStore {
  _MockStore._();
  static final instance = _MockStore._();

  final List<_G> _goals = [
    _G(
      id: 'g1',
      title: 'Down payment — Bandra apartment',
      target: 8500000,
      saved: 1250000,
      targetDate: DateTime.now().add(const Duration(days: 730)),
      autoSaveAmount: 15000,
      autoSaveFrequency: 'MONTHLY',
      roundUp: true,
      propertyId: 'p1',
      propertyTitle: '3 BHK Sea-facing Apartment in Bandra',
      propertyPrice: 42500000,
      txns: [
        _T(900000, 'DEPOSIT', 'Opening deposit', 120),
        _T(15000, 'DEPOSIT', 'Auto-save', 60),
        _T(15000, 'DEPOSIT', 'Auto-save', 30),
        _T(320000, 'DEPOSIT', 'Bonus saved', 5),
      ],
    ),
    _G(
      id: 'g2',
      title: 'Dream home fund',
      target: 2000000,
      saved: 640000,
      targetDate: DateTime.now().add(const Duration(days: 1095)),
      autoSaveAmount: 8000,
      autoSaveFrequency: 'MONTHLY',
      roundUp: false,
      txns: [
        _T(500000, 'DEPOSIT', 'Initial', 200),
        _T(8000, 'DEPOSIT', 'Auto-save', 40),
        _T(132000, 'DEPOSIT', 'Saved up', 8),
      ],
    ),
  ];

  SavingsGoal _decorate(_G g, {bool withTxns = false}) {
    final remaining = (g.target - g.saved).clamp(0, g.target);
    final progress = g.target > 0 ? (g.saved / g.target).clamp(0.0, 1.0) : 0.0;
    int? monthsLeft;
    num? suggested;
    num projected = g.saved;
    if (g.targetDate != null) {
      final days = g.targetDate!.difference(DateTime.now()).inDays.clamp(0, 100000);
      monthsLeft = (days / 30).ceil();
      if (monthsLeft > 0) suggested = (remaining / monthsLeft).round();
      projected = (g.saved * (1 + (g.interestRate / 100) * (days / 365))).round();
    }
    return SavingsGoal(
      id: g.id,
      title: g.title,
      targetAmount: g.target,
      savedAmount: g.saved,
      remaining: remaining,
      progress: progress.toDouble(),
      targetDate: g.targetDate,
      monthsLeft: monthsLeft,
      suggestedMonthly: suggested,
      interestRate: g.interestRate,
      projectedValue: projected,
      autoSaveAmount: g.autoSaveAmount,
      autoSaveFrequency: g.autoSaveFrequency,
      roundUpEnabled: g.roundUp,
      status: g.saved >= g.target ? 'COMPLETED' : g.status,
      property: g.propertyId == null
          ? null
          : GoalProperty(id: g.propertyId!, slug: g.propertyId!, title: g.propertyTitle ?? '', price: g.propertyPrice ?? 0),
      transactions: withTxns
          ? (g.txns..sort((a, b) => b.at.compareTo(a.at)))
              .map((t) => SavingsTransaction(id: t.id, amount: t.amount, type: t.type, note: t.note, createdAt: t.at))
              .toList()
          : const [],
    );
  }

  SavingsSummary summary() {
    final goals = _goals.map((g) => _decorate(g)).toList();
    final totalSaved = goals.fold<num>(0, (s, g) => s + g.savedAmount);
    final totalTarget = goals.fold<num>(0, (s, g) => s + g.targetAmount);
    final projected = goals.fold<num>(0, (s, g) => s + g.projectedValue);
    final monthStart = DateTime(DateTime.now().year, DateTime.now().month);
    final savedThisMonth = _goals
        .expand((g) => g.txns)
        .where((t) => t.type == 'DEPOSIT' && t.at.isAfter(monthStart))
        .fold<num>(0, (s, t) => s + t.amount);
    return SavingsSummary(
      totalSaved: totalSaved,
      totalTarget: totalTarget,
      projectedTotal: projected,
      estimatedEarnings: projected - totalSaved,
      activeGoals: goals.where((g) => g.status == 'ACTIVE').length,
      completedGoals: goals.where((g) => g.status == 'COMPLETED').length,
      savedThisMonth: savedThisMonth,
      goals: goals,
    );
  }

  SavingsGoal goal(String id) => _decorate(_find(id), withTxns: true);

  SavingsGoal deposit(String id, num amount, String? note) {
    final g = _find(id);
    g.saved += amount;
    g.txns.add(_T(amount, 'DEPOSIT', note ?? 'Added money', 0));
    return _decorate(g, withTxns: true);
  }

  SavingsGoal withdraw(String id, num amount) {
    final g = _find(id);
    g.saved = (g.saved - amount).clamp(0, g.target);
    g.txns.add(_T(amount, 'WITHDRAWAL', 'Withdrawn', 0));
    return _decorate(g, withTxns: true);
  }

  SavingsGoal create({
    required String title,
    num? targetAmount,
    String? propertyId,
    String? propertyTitle,
    num? propertyPrice,
    DateTime? targetDate,
    num? autoSaveAmount,
    String? autoSaveFrequency,
    bool roundUpEnabled = false,
  }) {
    final target = targetAmount ?? (propertyPrice != null ? (propertyPrice * 0.2).round() : 1000000);
    final g = _G(
      id: 'g${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      target: target,
      saved: 0,
      targetDate: targetDate,
      autoSaveAmount: autoSaveAmount,
      autoSaveFrequency: autoSaveFrequency,
      roundUp: roundUpEnabled,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      propertyPrice: propertyPrice,
      txns: [],
    );
    _goals.insert(0, g);
    return _decorate(g, withTxns: true);
  }

  void delete(String id) => _goals.removeWhere((g) => g.id == id);

  _G _find(String id) => _goals.firstWhere((g) => g.id == id, orElse: () => _goals.first);
}

class _G {
  _G({
    required this.id,
    required this.title,
    required this.target,
    required this.saved,
    required this.txns,
    this.targetDate,
    this.autoSaveAmount,
    this.autoSaveFrequency,
    this.roundUp = false,
    this.interestRate = 5,
    this.status = 'ACTIVE',
    this.propertyId,
    this.propertyTitle,
    this.propertyPrice,
  });
  final String id;
  String title;
  num target;
  num saved;
  DateTime? targetDate;
  num? autoSaveAmount;
  String? autoSaveFrequency;
  bool roundUp;
  double interestRate;
  String status;
  String? propertyId;
  String? propertyTitle;
  num? propertyPrice;
  final List<_T> txns;
}

class _T {
  _T(this.amount, this.type, this.note, int daysAgo)
      : id = 't${DateTime.now().microsecondsSinceEpoch}',
        at = DateTime.now().subtract(Duration(days: daysAgo));
  final String id;
  final num amount;
  final String type;
  final String? note;
  final DateTime at;
}

final savingsRepositoryProvider = Provider<SavingsRepository>(
  (ref) => SavingsRepository(ref.watch(dioProvider)),
);

final savingsSummaryProvider = FutureProvider<SavingsSummary>(
  (ref) => ref.watch(savingsRepositoryProvider).summary(),
);

final goalDetailProvider = FutureProvider.family<SavingsGoal, String>(
  (ref, id) => ref.watch(savingsRepositoryProvider).goal(id),
);
