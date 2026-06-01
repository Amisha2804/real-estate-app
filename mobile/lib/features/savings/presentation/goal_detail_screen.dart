import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/savings_repository.dart';
import '../domain/savings_models.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});
  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(goalDetailProvider(goalId));
    return Scaffold(
      appBar: AppBar(title: const Text('Goal')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed: $e')),
        data: (g) => _content(context, ref, g),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, SavingsGoal g) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        // Progress hero
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 150,
                width: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: CircularProgressIndicator(
                        value: g.progress,
                        strokeWidth: 12,
                        backgroundColor: AppColors.primary.withOpacity(.12),
                        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${(g.progress * 100).toStringAsFixed(0)}%',
                            style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
                        const Text('saved', style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(g.title, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
              const SizedBox(height: 6),
              Text('${Formatters.price(g.savedAmount)}  of  ${Formatters.price(g.targetAmount)}',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Insight tiles
        Row(
          children: [
            _tile(theme, 'Still need', Formatters.price(g.remaining), Icons.flag_outlined),
            const SizedBox(width: 12),
            if (g.suggestedMonthly != null)
              _tile(theme, 'Save/month', Formatters.price(g.suggestedMonthly!), Icons.calendar_month_outlined)
            else
              _tile(theme, 'Projected', Formatters.price(g.projectedValue), Icons.trending_up_rounded),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_graph_rounded, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'At ${g.interestRate.toStringAsFixed(0)}% boost, your savings could grow to '
                  '${Formatters.price(g.projectedValue)} by the target date.',
                  style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF8A5A00)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _amountSheet(context, ref, g, deposit: false),
                icon: const Icon(Icons.south_west_rounded, size: 18),
                label: const Text('Withdraw'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: 'Add money',
                icon: Icons.add_rounded,
                onPressed: () => _amountSheet(context, ref, g, deposit: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Passbook', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (g.transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('No transactions yet.', style: theme.textTheme.bodyMedium),
          )
        else
          ...g.transactions.map((t) => _txnRow(theme, t)),
      ],
    );
  }

  Widget _tile(ThemeData theme, String label, String value, IconData icon) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(height: 10),
              Text(value, style: theme.textTheme.titleMedium),
              Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
            ],
          ),
        ),
      );

  Widget _txnRow(ThemeData theme, SavingsTransaction t) {
    final credit = t.isCredit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (credit ? AppColors.success : AppColors.error).withOpacity(.12),
              shape: BoxShape.circle,
            ),
            child: Icon(credit ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 16, color: credit ? AppColors.success : AppColors.error),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.note ?? (credit ? 'Deposit' : 'Withdrawal'), style: theme.textTheme.titleMedium),
                Text(Formatters.relativeTime(t.createdAt), style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          Text('${credit ? '+' : '−'}${Formatters.price(t.amount)}',
              style: TextStyle(fontWeight: FontWeight.w700, color: credit ? AppColors.success : AppColors.error)),
        ],
      ),
    );
  }

  void _amountSheet(BuildContext context, WidgetRef ref, SavingsGoal g, {required bool deposit}) {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(sheetCtx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(deposit ? 'Add money' : 'Withdraw', style: Theme.of(sheetCtx).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(prefixText: '₹ ', hintText: 'Amount'),
            ),
            const SizedBox(height: 10),
            if (deposit)
              Wrap(
                spacing: 8,
                children: [5000, 10000, 25000, 50000]
                    .map((a) => ActionChip(
                          label: Text('₹${Formatters.compact(a)}'),
                          onPressed: () => controller.text = '$a',
                        ))
                    .toList(),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: deposit ? 'Add to goal' : 'Withdraw',
              onPressed: () async {
                final amt = num.tryParse(controller.text) ?? 0;
                if (amt <= 0) return;
                Navigator.pop(sheetCtx);
                final repo = ref.read(savingsRepositoryProvider);
                if (deposit) {
                  await repo.deposit(g.id, amt);
                } else {
                  await repo.withdraw(g.id, amt);
                }
                ref.invalidate(goalDetailProvider(g.id));
                ref.invalidate(savingsSummaryProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(deposit ? 'Added ${Formatters.price(amt)} 🎉' : 'Withdrew ${Formatters.price(amt)}')),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
