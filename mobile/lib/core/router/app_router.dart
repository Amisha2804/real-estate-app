import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/property/presentation/property_detail_screen.dart';
import '../../features/property/domain/property_model.dart';
import '../../features/chat/presentation/chat_thread_screen.dart';
import '../../features/tools/presentation/emi_calculator_screen.dart';
import '../../features/savings/presentation/create_goal_screen.dart';
import '../../features/savings/presentation/goal_detail_screen.dart';
import '../../features/agent/presentation/agent_shell.dart';
import '../../features/agent/presentation/property_form_screen.dart';
import '../../features/agent/presentation/subscription_screen.dart';
import '../../features/admin/presentation/admin_shell.dart';
import '../../features/admin/presentation/admin_approvals_screen.dart';
import '../../features/admin/presentation/admin_users_screen.dart';
import '../../features/admin/presentation/admin_agents_screen.dart';
import '../../features/admin/presentation/admin_reports_screen.dart';
import '../../features/admin/presentation/admin_banners_screen.dart';
import '../../features/admin/presentation/admin_broadcast_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: Routes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: Routes.otp,
        builder: (_, state) {
          final extra = (state.extra as Map?) ?? const {};
          return OtpScreen(
            phone: (extra['phone'] ?? '') as String,
            devCode: extra['devCode'] as String?,
          );
        },
      ),

      // ───── User ─────
      GoRoute(path: Routes.main, builder: (_, __) => const MainShell()),
      GoRoute(
        path: '${Routes.property}/:slug',
        builder: (_, state) => PropertyDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '${Routes.chatThread}/:id',
        builder: (_, state) => ChatThreadScreen(
          conversationId: state.pathParameters['id']!,
          name: (state.extra as String?) ?? 'Chat',
        ),
      ),
      GoRoute(
        path: Routes.emi,
        builder: (_, state) => EmiCalculatorScreen(initialAmount: state.extra as num?),
      ),

      // ───── GharGullak (savings) ─────
      GoRoute(
        path: Routes.savingsCreate,
        builder: (_, state) => CreateGoalScreen(seed: state.extra as GoalSeed?),
      ),
      GoRoute(
        path: '${Routes.savingsGoal}/:id',
        builder: (_, state) => GoalDetailScreen(goalId: state.pathParameters['id']!),
      ),

      // ───── Agent ─────
      GoRoute(path: Routes.agent, builder: (_, __) => const AgentShell()),
      GoRoute(
        path: Routes.agentPropertyForm,
        builder: (_, state) => PropertyFormScreen(existing: state.extra as Property?),
      ),
      GoRoute(path: Routes.agentSubscription, builder: (_, __) => const SubscriptionScreen()),

      // ───── Admin ─────
      GoRoute(path: Routes.admin, builder: (_, __) => const AdminShell()),
      GoRoute(path: Routes.adminApprovals, builder: (_, __) => const AdminApprovalsScreen()),
      GoRoute(path: Routes.adminUsers, builder: (_, __) => const AdminUsersScreen()),
      GoRoute(path: Routes.adminAgents, builder: (_, __) => const AdminAgentsScreen()),
      GoRoute(path: Routes.adminReports, builder: (_, __) => const AdminReportsScreen()),
      GoRoute(path: Routes.adminBanners, builder: (_, __) => const AdminBannersScreen()),
      GoRoute(path: Routes.adminBroadcast, builder: (_, __) => const AdminBroadcastScreen()),
    ],
  );
});
