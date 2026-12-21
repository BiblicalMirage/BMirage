// WCAG AA contrast check for every text colour on every surface it is drawn on,
// in both the Night and Day themes, including the data-driven jewel colours.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:bmirage/theme/tokens.dart';
import 'package:bmirage/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _lum(Color c) {
  double ch(double v) => v <= .03928 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  return .2126 * ch(c.r) + .7152 * ch(c.g) + .0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, "0")}';

Color over(Color top, Color under) => Color.alphaBlend(top, under);

void main() {
  for (final d in [DC.night, DC.day]) {
    final name = d.dark ? 'night' : 'day';
    // Every background a text can sit on: page, cards, inner panels, tinted cards (both gradient ends), nav bar.
    Map<String, Color> grounds(Color? tint) => {
      'bg': d.bg, 'surface': d.surface, 'surface2': d.surface2,
      'card-end': over(d.surface2.withValues(alpha: .5), d.surface),
      'verse-panel': over(d.surface2.withValues(alpha: d.dark ? .55 : .7), d.surface),
      'navbar': over(d.surface.withValues(alpha: .92), d.bg),
      if (tint != null) 'tinted': over(tint.withValues(alpha: d.dark ? .20 : .13), d.surface),
      if (tint != null) 'tinted+panel': over(d.surface2.withValues(alpha: d.dark ? .55 : .7), over(tint.withValues(alpha: d.dark ? .20 : .13), d.surface)),
      if (tint != null) 'chip-selected': over(tint.withValues(alpha: .18), d.surface),
      if (tint != null) 'badge': over(tint.withValues(alpha: .13), over(tint.withValues(alpha: d.dark ? .20 : .13), d.surface)),
    };

    test('$name: ink and muted text on all surfaces (>= 4.5)', () {
      final fails = <String>[];
      for (final tint in [null, ...d.jewels, d.gold]) {
        grounds(tint).forEach((g, bg) {
          if (contrast(d.ink, bg) < 7) fails.add('ink on $g ${tint == null ? '' : _hex(tint)} = ${contrast(d.ink, bg).toStringAsFixed(2)}');
          if (g != 'badge' && contrast(d.muted, bg) < 4.5) fails.add('muted on $g ${tint == null ? '' : _hex(tint)} = ${contrast(d.muted, bg).toStringAsFixed(2)}');
        });
      }
      expect(fails, isEmpty);
    });

    test('$name: jewel and gold text on their own tinted cards (>= 4.5)', () {
      final fails = <String>[];
      for (final c in [...d.jewels, d.gold]) {
        grounds(c).forEach((g, bg) { if (g == 'badge') return; /* badge text is ink */ final r = contrast(c, bg); if (r < 4.5) fails.add('${_hex(c)} on $g = ${r.toStringAsFixed(2)}'); });
      }
      expect(fails, isEmpty);
    });

    test('$name: gold button text', () {
      expect(contrast(d.onGold, DC.goldFill), greaterThanOrEqualTo(7));
    });

    test('$name: every colour that comes from the content data', () {
      final hexes = <String>{};
      for (final l in ['te', 'kn', 'hi', 'ta']) {
        final f = File('assets/data/$l/hub.json');
        if (!f.existsSync()) continue;
        hexes.addAll(RegExp(r'"color":\s*"(#[0-9a-fA-F]{6})"').allMatches(f.readAsStringSync()).map((m) => m.group(1)!));
        final p = File('assets/data/$l/pamphlets.json').readAsStringSync();
        hexes.addAll(RegExp(r'"color":\s*"(#[0-9a-fA-F]{6})"').allMatches(p).map((m) => m.group(1)!));
        final c = jsonDecode(File('assets/data/$l/contra.json').readAsStringSync())['CONTRA']['topics'] as List;
        hexes.addAll(c.map((t) => '${t['color']}'));
      }
      expect(hexes, isNotEmpty);
      final fails = <String>[];
      for (final h in hexes) {
        final c = dataColorFor(d, h);
        grounds(c).forEach((g, bg) { if (g == 'badge') return; /* badge text is ink */ final r = contrast(c, bg); if (r < 4.5) fails.add('$h → ${_hex(c)} on $g = ${r.toStringAsFixed(2)}'); });
      }
      expect(fails, isEmpty);
    });
  }
}
