import 'package:flutter/material.dart';

import '../database/music_database.dart';

class PaletteDef {
  const PaletteDef(this.name, this.mood, this.lightBg, this.lightText, this.darkBg,
      this.darkText, this.accent, this.swatches);
  final String name;
  final String mood;
  final Color lightBg, lightText, darkBg, darkText, accent;
  final List<Color> swatches;
}

const palettes = <PaletteDef>[
  PaletteDef(
    'Apple Modern', 'Clean, minimal',
    Color(0xFFF5F5F7), Color(0xFF1D1D1F), Color(0xFF1D1D1F), Color(0xFFF5F5F7),
    Color(0xFF007AFF),
    [Color(0xFFF5F5F7), Color(0xFF1D1D1F), Color(0xFFAAAAAA), Color(0xFF007AFF)],
  ),
  PaletteDef(
    'Vibrant Sunset', 'Warm, expressive',
    Color(0xFFEADADA), Color(0xFF4D3A4D), Color(0xFF4D3A4D), Color(0xFFEADADA),
    Color(0xFFBE5CA9),
    [Color(0xFF4D3A4D), Color(0xFFBE5CA9), Color(0xFFD59CC5), Color(0xFFEADADA)],
  ),
  PaletteDef(
    'Earthy Minimal', 'Natural, calm',
    Color(0xFFF8F6EE), Color(0xFF2E3A2F), Color(0xFF2E3A2F), Color(0xFFF8F6EE),
    Color(0xFFC96F4F),
    [Color(0xFF2E3A2F), Color(0xFF6B7F5B), Color(0xFFD9C9B2), Color(0xFFC96F4F), Color(0xFFF8F6EE)],
  ),
];

class ThemeController extends ChangeNotifier {
  int index = 0;
  bool dark = false;

  PaletteDef get palette => palettes[index];

  Future<void> load() async {
    index = int.tryParse(await MusicDatabase.pref('palette') ?? '') ?? 0;
    if (index < 0 || index >= palettes.length) index = 0;
    dark = (await MusicDatabase.pref('dark')) == '1';
  }

  void setPalette(int i) {
    index = i;
    MusicDatabase.setPref('palette', '$i');
    notifyListeners();
  }

  void setDark(bool v) {
    dark = v;
    MusicDatabase.setPref('dark', v ? '1' : '0');
    notifyListeners();
  }

  ThemeData get data {
    final p = palette;
    final bg = dark ? p.darkBg : p.lightBg;
    final tx = dark ? p.darkText : p.lightText;
    final scheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: p.accent,
      onPrimary: Colors.white,
      surface: bg,
      onSurface: tx,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      splashFactory: InkRipple.splashFactory,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: tx, displayColor: tx),
      dividerColor: tx.withValues(alpha: 0.08),
      popupMenuTheme: PopupMenuThemeData(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: p.accent,
        inactiveTrackColor: tx.withValues(alpha: 0.15),
        thumbColor: p.accent,
        overlayShape: SliderComponentShape.noOverlay,
      ),
    );
  }
}
