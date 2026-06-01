import 'package:flutter/material.dart';
import '../../profile/presentation/profile_screen.dart';
import 'agent_dashboard_screen.dart';
import 'agent_listings_screen.dart';
import 'agent_leads_screen.dart';

/// Bottom-navigation shell for the AGENT role.
class AgentShell extends StatefulWidget {
  const AgentShell({super.key});

  @override
  State<AgentShell> createState() => _AgentShellState();
}

class _AgentShellState extends State<AgentShell> {
  int _index = 0;

  static const _tabs = [
    AgentDashboardScreen(),
    AgentListingsScreen(),
    AgentLeadsScreen(),
    ProfileScreen(),
  ];

  static const _items = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    (Icons.home_work_outlined, Icons.home_work_rounded, 'Listings'),
    (Icons.people_alt_outlined, Icons.people_alt_rounded, 'Leads'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 16, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (i) {
                final active = _index == i;
                final item = _items[i];
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _index = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(active ? item.$2 : item.$1,
                              color: active ? theme.colorScheme.primary : theme.unselectedWidgetColor),
                          const SizedBox(height: 4),
                          Text(item.$3,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                color: active ? theme.colorScheme.primary : theme.unselectedWidgetColor,
                              )),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
