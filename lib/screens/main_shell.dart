import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'boards_screen.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    SearchScreen(),
    _CreatePlaceholder(),
    InboxScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _index,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          border: Border(top: BorderSide(color: AppTheme.divider, width: 0.5)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                    icon: Icons.home_rounded,
                    outlineIcon: Icons.home_outlined,
                    selected: _index == 0,
                    onTap: () => setState(() => _index = 0)),
                _NavItem(
                    icon: Icons.search_rounded,
                    outlineIcon: Icons.search,
                    selected: _index == 1,
                    onTap: () => setState(() => _index = 1)),
                // Create button
                GestureDetector(
                  onTap: () => _showCreateSheet(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: AppTheme.textPrimary, size: 24),
                  ),
                ),
                _NavItem(
                    icon: Icons.chat_bubble_rounded,
                    outlineIcon: Icons.chat_bubble_outline_rounded,
                    selected: _index == 3,
                    onTap: () => setState(() => _index = 3)),
                _NavItem(
                    icon: Icons.person_rounded,
                    outlineIcon: Icons.person_outline_rounded,
                    selected: _index == 4,
                    onTap: () => setState(() => _index = 4)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Spacer(),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 16),
            Text('Start creating now',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _CreateOption(
                    icon: Icons.push_pin_outlined,
                    label: 'Pin',
                    onTap: () => Navigator.pop(context)),
                _CreateOption(
                    icon: Icons.collections_outlined,
                    label: 'Collage',
                    onTap: () => Navigator.pop(context)),
                _CreateOption(
                    icon: Icons.dashboard_outlined,
                    label: 'Board',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _index = 2);
                    }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlineIcon;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outlineIcon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(
          selected ? icon : outlineIcon,
          color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
          size: 26,
        ),
      ),
    );
  }
}

class _CreateOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CreateOption(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: AppTheme.textPrimary, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

class _CreatePlaceholder extends StatelessWidget {
  const _CreatePlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox();
}
