import 'package:flutter/material.dart';
import '../home/presentation/home_screen.dart';
import '../favorites/presentation/favorites_screen.dart';
import '../chat/presentation/chat_list_screen.dart';
import '../profile/presentation/profile_screen.dart';
import '../savings/presentation/savings_dashboard_screen.dart';

/// Bottom-navigation shell hosting the primary tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    SavingsDashboardScreen(),
    FavoritesScreen(),
    ChatListScreen(),
    ProfileScreen(),
  ];

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.savings_outlined, Icons.savings_rounded, 'GharGullak'),
    (Icons.favorite_border_rounded, Icons.favorite_rounded, 'Saved'),
    (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chats'),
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
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 16, offset: const Offset(0, -2)),
          ],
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
