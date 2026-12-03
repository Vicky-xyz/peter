import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/music_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeController>();
    final cs = Theme.of(context).colorScheme;
    final title = Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          children: [
            Text('Settings',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            Text('Appearance', style: title),
            const SizedBox(height: 12),
            for (var i = 0; i < palettes.length; i++) ...[
              Glass(
                radius: 20,
                borderColor: t.index == i ? cs.primary : null,
                onTap: () => t.setPalette(i),
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(palettes[i].name,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(palettes[i].mood, style: TextStyle(color: hintColor(context))),
                    ]),
                  ),
                  for (final c in palettes[i].swatches)
                    Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(left: 6),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.onSurface.withValues(alpha: 0.15)),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 10),
            ],
            Glass(
              radius: 20,
              child: SwitchListTile(
                title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w600)),
                value: t.dark,
                onChanged: t.setDark,
              ),
            ),
            const SizedBox(height: 28),
            Text('Library', style: title),
            const SizedBox(height: 12),
            Glass(
              radius: 20,
              child: ListTile(
                title: const Text('Clear library', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('Removes entries and playlists. Files stay on disk.',
                    style: TextStyle(color: hintColor(context))),
                onTap: () async {
                  final m = context.read<MusicProvider>();
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Clear library?'),
                      content: const Text('Your audio files are not deleted.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel')),
                        FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Clear')),
                      ],
                    ),
                  );
                  if (ok == true) await m.clearLibrary();
                },
              ),
            ),
            const SizedBox(height: 28),
            Text('PETER 1.0.0 · Local playback only',
                textAlign: TextAlign.center, style: TextStyle(color: hintColor(context))),
          ],
        ),
      ),
    );
  }
}
