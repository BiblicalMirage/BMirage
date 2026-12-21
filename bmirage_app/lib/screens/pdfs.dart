import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/downloads.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';

/// Every PDF the site offers, in one place: the hidden gospels (in the reader's language and in English)
/// and the family storybooks. Each button saves the file to Downloads › BiblicalMirage.
class PdfLibrary extends StatelessWidget {
  const PdfLibrary({super.key});
  static Future<(List, Map<String, dynamic>)> _load(String lang) async => (await Repo.catalog(lang), await Repo.family(lang));
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang!; final d = DC.of(context);
    return Loader<(List, Map<String, dynamic>)>(
      future: _load(lang),
      builder: (c, data) {
        final (cat, fam) = data;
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
        return DCPage(
          eyebrow: 'PDF', title: S.r(lang, 'allPdfs'), titleEn: S.english('allPdfs'), sub: S.r(lang, 'allPdfsSub'), subEn: S.english('allPdfsSub'), accent: d.gold,
          slivers: [SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
            SectionHead(S.pair(lang, 'gospels')),
            for (final g in cat.map((e) => Map<String, dynamic>.from(e)))
              if ((g['pdfs'] as Map?)?.isNotEmpty ?? false)
                row(title: '${g['title_r'] ?? g['te_title'] ?? g['title']}', titleEn: g['title'], color: d.amethyst,
                    regional: g['pdfs']['te'] == null ? null : base.resolve(g['pdfs']['te']).toString(),
                    english: g['pdfs']['en'] == null ? null : base.resolve(g['pdfs']['en']).toString()),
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
