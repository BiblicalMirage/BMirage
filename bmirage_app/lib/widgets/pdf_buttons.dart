import 'package:flutter/material.dart';
import '../data/downloads.dart';
import '../l10n/strings.dart';
import 'page.dart';

const _root = 'https://biblicalmirage.github.io/BMirage/';

/// Address of one of the site's section PDFs ('contradictions' or 'boothulu'), as the site's
/// pdfPath() in assets/site.js builds it. kind: 'r' regional, 'both' regional + English, 'en'.
/// Telugu files sit at the site root (Mandali font); the other languages in their folder;
/// English files only once, at the root.
String sectionPdf(String lang, String dir, String id, String kind) {
  if (kind == 'en') return '$_root$dir/${id}_en.pdf';
  if (lang == 'te') return '$_root$dir/${id}_${kind == 'both' ? 'both' : 'te'}_mandali.pdf';
  return '$_root$lang/$dir/${id}_${kind == 'both' ? 'both' : lang}.pdf';
}

/// The three download buttons for a section PDF. In the English-only app language the
/// regional versions are still offered, named in English.
class SectionPdfButtons extends StatelessWidget {
  final String lang, dir, id, title;
  const SectionPdfButtons({super.key, required this.lang, required this.dir, required this.id, required this.title});

  @override
  Widget build(BuildContext context) {
    final name = S.ui == 'en' ? S.englishName[lang]! : S.native[lang]!;
    void get(String kind) => Downloads.pdf(context, sectionPdf(lang, dir, id, kind), title: '$title · PDF');
    return Wrap(spacing: 10, runSpacing: 10, children: [
      GoldButton(text: 'PDF · $name', icon: Icons.download_rounded, onPressed: () => get('r')),
      LineButton(text: 'PDF · $name + English', icon: Icons.download_rounded, onPressed: () => get('both')),
      LineButton(text: 'PDF · English', icon: Icons.download_rounded, onPressed: () => get('en')),
    ]);
  }
}

/// Address of a pamphlet PDF, as the site's pdfPath('pamphlets', …) builds it: Telugu and English at the
/// site root, the other languages in their folder. kind: 'r' regional, 'en' English.
String pamphletPdf(String lang, String id, String kind) {
  if (kind == 'en' || lang == 'te') return '${_root}pamphlets/${id}_${kind == 'en' ? 'en' : 'te'}.pdf';
  return '$_root$lang/pamphlets/${id}_$lang.pdf';
}

/// The two download buttons for a pamphlet PDF (reader's language, English).
class PamphletPdfButtons extends StatelessWidget {
  final String lang, id, title;
  const PamphletPdfButtons({super.key, required this.lang, required this.id, required this.title});
  @override
  Widget build(BuildContext context) {
    final name = S.ui == 'en' ? S.englishName[lang]! : S.native[lang]!;
    void get(String kind) => Downloads.pdf(context, pamphletPdf(lang, id, kind), title: '$title · PDF');
    return Wrap(spacing: 10, runSpacing: 10, children: [
      GoldButton(text: 'PDF · $name', icon: Icons.download_rounded, onPressed: () => get('r')),
      LineButton(text: 'PDF · English', icon: Icons.download_rounded, onPressed: () => get('en')),
    ]);
  }
}
