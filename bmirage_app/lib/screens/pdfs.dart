import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/downloads.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/pdf_buttons.dart';
import '../widgets/ui.dart';

/// Every PDF the site offers, in one place: the hidden gospels, the contradiction topics, the explicit
/// passages (each in the reader's language, with English, and in English) and the family storybooks. Each button saves the file to Downloads › BiblicalMirage.
class PdfLibrary extends StatelessWidget {
  const PdfLibrary({super.key});
  static Future<(List, Map<String, dynamic>, Map<String, dynamic>, List, Map<String, dynamic>)> _load(String lang) async =>
      (await Repo.catalog(lang), await Repo.family(lang), await Repo.contra(lang), await Repo.boothulu(lang), await Repo.pamphlets(lang));
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<(List, Map<String, dynamic>, Map<String, dynamic>, List, Map<String, dynamic>)>(
      future: _load(lang),
      builder: (c, data) {
        final (cat, fam, contra, explicit, pam) = data;
        final pams = {for (final p in List<Map<String, dynamic>>.from(pam['PAMPHLETS'] ?? const [])) p['id']: p};
        final pcats = List<Map<String, dynamic>>.from(pam['PCATS'] ?? const []);
        final pnt = pam['PNT'] as Map<String, dynamic>?;
        final topics = List<Map<String, dynamic>>.from(contra['topics'] ?? const []);
        final base = Uri.parse(siteBase(lang));
        final books = List<Map<String, dynamic>>.from(fam['chapters'] ?? const []);
        final pdfs = List<String>.from(fam['pdfs'] ?? const []), pdfsEn = List<String>.from(fam['pdfsEn'] ?? const []);
        final pb = fam['pdfbase'] as String? ?? '';
        final regionalName = S.ui == 'en' ? S.englishName[lang]! : S.native[lang]!;
        Widget row({required String title, String? titleEn, required Color color, String? regional, String? english, String? emoji}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(tint: color, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Bi(r: emoji == null ? title : '$emoji  $title', en: titleEn == null || emoji == null ? titleEn : '$emoji  $titleEn', maxLines: 2, gap: 2, style: (reg) => T.title(c, regional: reg, lang: lang, size: 17)),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
              if (regional != null) GoldButton(text: 'PDF · $regionalName', icon: Icons.download_rounded, onPressed: () => Downloads.pdf(c, regional, title: '$title · PDF')),
              if (english != null) LineButton(text: 'PDF · English', icon: Icons.download_rounded, onPressed: () => Downloads.pdf(c, english, title: '${titleEn ?? title} · PDF')),
            ]),
          ])),
        );
        Widget section({required String dir, required String id, required String title, String? titleEn, required Color color, String? lead}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(tint: color, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Bi(r: lead == null ? title : '$lead  $title', en: titleEn == null || lead == null ? titleEn : '$lead  $titleEn', maxLines: 2, gap: 2, style: (reg) => T.title(c, regional: reg, lang: lang, size: 17)),
            const SizedBox(height: 10),
            SectionPdfButtons(lang: lang, dir: dir, id: id, title: title),
          ])),
        );
        return DCPage(
          eyebrow: 'PDF', title: S.r(lang, 'allPdfs'), titleEn: S.english('allPdfs'), sub: S.r(lang, 'allPdfsSub'), subEn: S.english('allPdfsSub'), accent: d.gold,
          slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
            SectionHead(S.pair(lang, 'gospels')),
            for (final g in cat.map((e) => Map<String, dynamic>.from(e)))
              if ((g['pdfs'] as Map?)?.isNotEmpty ?? false)
                row(title: '${g['title_r'] ?? g['te_title'] ?? g['title']}', titleEn: g['title'], color: d.amethyst,
                    regional: g['pdfs']['te'] == null ? null : base.resolve(g['pdfs']['te']).toString(),
                    english: g['pdfs']['en'] == null ? null : base.resolve(g['pdfs']['en']).toString()),
            SectionHead(S.pair(lang, 'contra')),
            section(dir: 'contradictions', id: 'all', title: S.r(lang, 'all'), titleEn: S.english('all'), color: d.gold, lead: '∞'),
            for (final t in topics)
              section(dir: 'contradictions', id: '${t['id']}', title: '${t['title_te']}', titleEn: t['title_en'], color: dataColor(c, t['color']), lead: t['icon']),
            SectionHead(S.pair(lang, 'pamphlets')),
            for (final cat in pcats)
              for (final id in List<String>.from(cat['topics'] ?? const []))
                if (pams[id] != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(
                  tint: dataColor(c, pams[id]!['color']), padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Bi(r: '${cat['icon'] ?? ''}  ${pams[id]!['title_te']}', en: '${cat['icon'] ?? ''}  ${pams[id]!['title_en']}', maxLines: 2, gap: 2,
                        style: (reg) => T.title(c, regional: reg, lang: lang, size: 17)),
                    const SizedBox(height: 10),
                    PamphletPdfButtons(lang: lang, id: id, title: pick(pams[id]!['title_te'], pams[id]!['title_en'])),
                  ]))),
            if (pnt != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(tint: d.gold, padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Bi(r: '📜  ${pnt['title_te']}', en: '📜  ${pnt['title_en']}', maxLines: 2, gap: 2, style: (reg) => T.title(c, regional: reg, lang: lang, size: 17)),
                const SizedBox(height: 10),
                PamphletPdfButtons(lang: lang, id: 'nt_original', title: pick(pnt['title_te'], pnt['title_en'])),
              ]))),
            SectionHead(S.pair(lang, 'boothulu')),
            section(dir: 'boothulu', id: 'all', title: S.r(lang, 'all'), titleEn: S.english('all'), color: d.amber, lead: '∞'),
            for (var i = 0; i < explicit.length; i++)
              section(dir: 'boothulu', id: '${explicit[i]['id']}', title: '${explicit[i]['title_te']}', titleEn: explicit[i]['title_en'], color: d.amber, lead: '${i + 1}'),
            if (books.isNotEmpty && pb.isNotEmpty) ...[
              SectionHead(S.pair(lang, 'storybooks')),
              for (final b in books)
                if (pdfs.contains(b['id']) || pdfsEn.contains(b['id']))
                  row(title: '${b['title']?['n'] ?? ''}', titleEn: b['title']?['en'], color: d.emerald, emoji: b['emoji'],
                      regional: pdfs.contains(b['id']) ? '$pb${b['id']}_$lang.pdf' : null,
                      english: pdfsEn.contains(b['id']) ? '$pb${b['id']}_en.pdf' : null),
            ],
          ]))],
        );
      },
    );
  }
}
