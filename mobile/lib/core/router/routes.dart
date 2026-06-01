/// Central place for route paths + role-based home resolution.
class Routes {
  Routes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const otp = '/otp';

  // User
  static const main = '/main';
  static const property = '/property'; // /property/:slug
  static const chatThread = '/chat'; // /chat/:id
  static const emi = '/emi';

  // GharGullak (savings)
  static const savingsCreate = '/savings/new';
  static const savingsGoal = '/savings/goal'; // /savings/goal/:id

  // Agent
  static const agent = '/agent';
  static const agentPropertyForm = '/agent/property-form';
  static const agentSubscription = '/agent/subscription';

  // Admin
  static const admin = '/admin';
  static const adminApprovals = '/admin/approvals';
  static const adminUsers = '/admin/users';
  static const adminAgents = '/admin/agents';
  static const adminReports = '/admin/reports';
  static const adminBanners = '/admin/banners';
  static const adminBroadcast = '/admin/broadcast';

  /// Landing route for a given role.
  static String homeFor(String role) => switch (role) {
        'ADMIN' => admin,
        'AGENT' => agent,
        _ => main,
      };
}
