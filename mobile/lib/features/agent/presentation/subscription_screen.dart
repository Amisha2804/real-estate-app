import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/agent_providers.dart';
import '../data/agent_repository.dart';
import '../domain/agent_models.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plansAsync = ref.watch(subscriptionPlansProvider);
    final analytics = ref.watch(agentAnalyticsProvider).valueOrNull;
    final currentPlan = analytics?.subscriptionPlan;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Plans')),
      body: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: 'Could not load plans', message: '$e'),
        data: (plans) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Choose the plan that grows with you',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text('Upgrade anytime. Cancel anytime.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            ...plans.map((p) => _planCard(context, ref, p, p.name == currentPlan)),
          ],
        ),
      ),
    );
  }

  Widget _planCard(BuildContext context, WidgetRef ref, SubscriptionPlanModel plan, bool isCurrent) {
    final theme = Theme.of(context);
    final highlighted = plan.name == 'Professional';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: highlighted ? AppColors.brandGradient : null,
        color: highlighted ? null : theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: highlighted ? null : Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(plan.name,
                  style: theme.textTheme.titleLarge?.copyWith(color: highlighted ? Colors.white : null)),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: (highlighted ? Colors.white : AppColors.success).withOpacity(.2),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Current',
                      style: TextStyle(
                          color: highlighted ? Colors.white : AppColors.success,
                          fontWeight: FontWeight.w700,
                          fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(plan.priceCents == 0 ? 'Free' : Formatters.price(plan.price),
                  style: theme.textTheme.headlineLarge?.copyWith(color: highlighted ? Colors.white : null)),
              if (plan.priceCents != 0)
                Text(' / ${plan.interval.toLowerCase()}',
                    style: TextStyle(color: highlighted ? Colors.white70 : AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          ...plan.features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 18, color: highlighted ? Colors.white : AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(f,
                            style: TextStyle(color: highlighted ? Colors.white : theme.textTheme.bodyLarge?.color))),
                  ],
                ),
              )),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: highlighted ? Colors.white : AppColors.primary,
                foregroundColor: highlighted ? AppColors.primary : Colors.white,
              ),
              onPressed: isCurrent
                  ? null
                  : () async {
                      await ref.read(agentRepositoryProvider).subscribe(plan.id);
                      ref.invalidate(agentAnalyticsProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Subscribed to ${plan.name}!')),
                        );
                      }
                    },
              child: Text(isCurrent ? 'Current Plan' : 'Choose ${plan.name}'),
            ),
          ),
        ],
      ),
    );
  }
}
