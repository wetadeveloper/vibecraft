import 'package:flutter/material.dart';
import '../../core/extensions/context_extensions.dart';
import '../create/create_screen.dart';
import '../home/home_screen.dart';
import '../library/library_screen.dart';
import '../player/mini_player.dart';
import '../profile/profile_screen.dart';

/// Bottom-nav host. Keeps the four tabs alive via [IndexedStack] and docks the
/// persistent [MiniPlayer] just above the bar so playback survives tab changes.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [HomeScreen(), CreateScreen(), LibraryScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: v.bg,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          DecoratedBox(
            decoration: BoxDecoration(
              color: v.surface,
              border: Border(top: BorderSide(color: v.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: l10n.navHome,
                      active: _index == 0,
                      onTap: () => setState(() => _index = 0),
                    ),
                    _NavItem(
                      icon: Icons.add_circle_outline_rounded,
                      label: l10n.navCreate,
                      active: _index == 1,
                      onTap: () => setState(() => _index = 1),
                    ),
                    _NavItem(
                      icon: Icons.library_music_outlined,
                      label: l10n.navLibrary,
                      active: _index == 2,
                      onTap: () => setState(() => _index = 2),
                    ),
                    _NavItem(
                      icon: Icons.person_outline_rounded,
                      label: l10n.navProfile,
                      active: _index == 3,
                      onTap: () => setState(() => _index = 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = context.vibe;
    final color = active ? v.primary : v.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
