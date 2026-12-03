import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/music_provider.dart';
import '../widgets/glass.dart';
import '../widgets/mini_player.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

const _tabs = ['Home', 'Library', 'Settings'];

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  late final MusicProvider _music;

  @override
  void initState() {
    super.initState();
    _music = context.read<MusicProvider>();
    _music.addListener(_onChange);
  }

  void _onChange() {
    final e = _music.error;
    if (e == null || !mounted) return;
    _music.clearError();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e)));
  }

  @override
  void dispose() {
    _music.removeListener(_onChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final body = IndexedStack(
      index: tab,
      children: const [HomeScreen(), LibraryScreen(), SettingsScreen()],
    );
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: wide
              ? Row(children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: 210,
                      child: Glass(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(10, 12, 10, 20),
                              child: Text('PETER',
                                  style: TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 2)),
                            ),
                            for (var i = 0; i < _tabs.length; i++)
                              _NavItem(
                                  label: _tabs[i],
                                  selected: tab == i,
                                  onTap: () => setState(() => tab = i)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(children: [
                      Expanded(child: body),
                      const MiniPlayer(),
                    ]),
                  ),
                ])
              : Column(children: [
                  Expanded(child: body),
                  const MiniPlayer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Glass(
                      radius: 24,
                      padding: const EdgeInsets.all(6),
                      child: Row(children: [
                        for (var i = 0; i < _tabs.length; i++)
                          Expanded(
                              child: _NavItem(
                                  label: _tabs[i],
                                  selected: tab == i,
                                  center: true,
                                  onTap: () => setState(() => tab = i))),
                      ]),
                    ),
                  ),
                ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.label, required this.selected, required this.onTap, this.center = false});
  final String label;
  final bool selected, center;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              label,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? cs.onPrimary : cs.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
