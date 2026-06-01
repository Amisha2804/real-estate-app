import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/savings_repository.dart';
import '../domain/savings_models.dart';

/// "GharGullak" — Gullak-style savings, but the goal is a home.
class SavingsDashboardScreen extends ConsumerWidget {
  const SavingsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final async = ref.watch(savingsSummaryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Text('GharGullak'),
            SizedBox(width: 6),
            Text('🐷', style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.savingsCreate),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Goal'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(savingsSummaryProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(title: 'Could not load', message: '$e', icon: Icons.savings_outlined),
          data: (s) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              _piggyCard(context, s),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your goals', style: theme.textTheme.titleLarge),
                  Text('${s.goals.length} total', style: theme.textTheme.bodyMedium),
                ],
              ),
              const SizedBox(height: 12),
              if (s.goals.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: EmptyState(
                    title: 'Start saving for your home',
                    message: 'Set a goal and let little savings add up — Gullak style.',
                    icon: Icons.savings_outlined,
                    action: PrimaryButton(
                      label: 'Create a goal',
                      expanded: false,
                      onPressed: () => context.push(Routes.savingsCreate),
                    ),
                  ),
                )
              else
                ...s.goals.map((g) => _goalCard(context, g)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _piggyCard(BuildContext context, SavingsSummary s) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total saved', style: TextStyle(color: Colors.white.withOpacity(.85))),
          const SizedBox(height: 6),
          Text(Formatters.price(s.totalSaved),
              style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('of ${Formatters.price(s.totalTarget)} goal',
              style: TextStyle(color: Colors.white.withOpacity(.85), fontSize: 13)),
          const SizedBox(height: 18),
          Row(
            children: [
              _miniStat('This month', Formatters.price(s.savedThisMonth)),
              _divider(),
              _miniStat('Est. earnings', '+${Formatters.price(s.estimatedEarnings)}'),
              _divider(),
              _miniStat('Active', '${s.activeGoals}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(.8), fontSize: 11)),
          ],
        ),
      );

  Widget _divider() => Container(width: 1, height: 30, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 12));

  Widget _goalCard(BuildContext context, SavingsGoal g) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => context.push('${Routes.savingsGoal}/${g.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.home_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                      if (g.status == 'COMPLETED')
                        const Text('Goal reached 🎉', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w700))
                      else if (g.monthsLeft != null)
                        Text('${g.monthsLeft} months left', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                Text('${(g.progress * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primary)),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: g.progress,
                minHeight: 9,
                backgroundColor: AppColors.primary.withOpacity(.12),
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(Formatters.price(g.savedAmount), style: theme.textTheme.titleMedium),
                Text('of ${Formatters.price(g.targetAmount)}', style: theme.textTheme.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
