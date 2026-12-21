import 'package:flutter/material.dart';
import '../data/app_state.dart';
import '../data/repo.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/page.dart';
import '../widgets/ui.dart';
import 'boothulu.dart';
import 'contra.dart';
import 'gospels.dart';
import 'pamphlets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = ''; String? _k;
  static const _kinds = ['c', 'p', 'b', 'g'];

  (String, IconData, Color) _meta(BuildContext c, String lang, String k) {
    final d = DC.of(c);
    return switch (k) {
      'c' => (S.r(lang, 'contra'), Icons.balance_rounded, d.ruby),
      'p' => (S.r(lang, 'pamphlets'), Icons.description_rounded, d.sapphire),
      'b' => (S.r(lang, 'boothulu'), Icons.warning_amber_rounded, d.amber),
      _ => (S.r(lang, 'gospels'), Icons.auto_stories_rounded, d.amethyst),
    };
  }

  void _open(BuildContext c, List e) {
    final href = '${e[3]}';
    switch (e[0]) {
      case 'c': push(c, ContraDetail.byId(href.split('#i=').last));
      case 'g': push(c, GospelReader(slug: href.replaceAll('.html', '')));
      case 'p': push(c, _PamphletById(href.replaceAll('pamphlet_', '').replaceAll('.html', '')));
      case 'b': push(c, _BoothuluById(href.split('#').last));
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context); final lang = st.lang!; final d = DC.of(context);
    return Loader<List>(future: Repo.search(lang), builder: (c, all) {
      final q = _q.trim().toLowerCase();
      final hits = q.isEmpty ? <List>[] : all.cast<List>().where((e) => (_k == null || e[0] == _k) &&
          '${e[1]} ${e[2]} ${e[4]}'.toLowerCase().contains(q)).take(200).toList();
      final saved = st.bookmarks.where((b) => b.startsWith('c:')).map((b) => b.substring(2)).toList();
      return DCPage(
        eyebrow: '${S.en('search')} · ${all.length}', title: S.r(lang, 'search'), titleEn: S.en('search'),
        slivers: [
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: TextField(
            autofocus: false, onChanged: (v) => setState(() => _q = v), textInputAction: TextInputAction.search,
            style: T.body(c, regional: true, lang: lang, size: 16),
            decoration: InputDecoration(hintText: S.r(lang, 'searchHint'), prefixIcon: Icon(Icons.search_rounded, color: d.gold)),
          ))),
          SliverToBoxAdapter(child: SizedBox(height: 44, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
            _chip(c, lang, S.r(lang, 'all'), null, d.gold),
            for (final k in _kinds) _chip(c, lang, _meta(c, lang, k).$1, k, _meta(c, lang, k).$3),
          ]))),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (q.isNotEmpty && hits.isEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(32),
              child: Text(S.r(lang, 'noResults'), textAlign: TextAlign.center, style: T.body(c, regional: true, lang: lang, color: d.muted)))),
          if (q.isEmpty && saved.isNotEmpty) SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.list(children: [
            SectionHead(S.en('saved')),
            Loader<Map<String, dynamic>>(future: Repo.contra(lang), builder: (c, data) {
              final items = {for (final i in List<Map<String, dynamic>>.from(data['items'])) i['id']: i};
              return Column(children: [for (final id in saved) if (items[id] != null) EntryCard(color: d.gold, icon: Icons.bookmark_rounded,
                  r: items[id]!['title_te'], en: items[id]!['title_en'], onTap: () => push(c, ContraDetail(item: items[id]!)))]);
            }),
          ])),
          SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 20), sliver: SliverList.builder(
            itemCount: hits.length,
            itemBuilder: (c, i) {
              final e = hits[i]; final m = _meta(c, lang, e[0]);
              return EntryCard(color: m.$3, icon: m.$2, meta: m.$1, r: '${e[1]}', en: '${e[2]}', onTap: () => _open(c, e));
            },
          )),
        ],
      );
    });
  }

  Widget _chip(BuildContext c, String lang, String label, String? k, Color col) {
    final d = DC.of(c); final sel = _k == k;
    return Padding(padding: const EdgeInsets.only(right: 8), child: Material(
      color: sel ? col.withValues(alpha: .18) : d.surface,
      shape: StadiumBorder(side: BorderSide(color: sel ? col : d.line)),
      child: InkWell(customBorder: const StadiumBorder(), onTap: () => setState(() => _k = k), child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Text(label, style: T.label(c, lang: lang, size: 13.5, color: sel ? d.ink : d.muted, w: sel ? 700 : 520)),
      )),
    ));
  }
}

class _PamphletById extends StatelessWidget {
  final String id;
  const _PamphletById(this.id);
  @override
  Widget build(BuildContext context) => Loader<Map<String, dynamic>>(future: Repo.pamphlets(AppScope.of(context).lang!), builder: (c, data) {
    final pnt = Map<String, dynamic>.from(data['PNT']);
    if (id == pnt['id'] || id == 'nt' || id.isEmpty) return PntReader(pnt: pnt);
    final p = List<Map<String, dynamic>>.from(data['PAMPHLETS']).where((x) => x['id'] == id).firstOrNull;
    return p == null ? PntReader(pnt: pnt) : PamphletReader(p: p);
  });
}

class _BoothuluById extends StatelessWidget {
  final String id;
  const _BoothuluById(this.id);
  @override
  Widget build(BuildContext context) => Loader<List>(future: Repo.boothulu(AppScope.of(context).lang!), builder: (c, secs) {
    for (final s in secs) {
      for (final it in s['items']) { if (it['id'] == id) return BoothuluItem(it: Map<String, dynamic>.from(it)); }
    }
    return const BoothuluList();
  });
}


/// The magnifier at the top of the main screens (search left the tab bar to make room for the explicit passages).
class SearchButton extends StatelessWidget {
  const SearchButton({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang ?? 'te';
    return IconButton(icon: Icon(Icons.search_rounded, color: DC.of(context).gold), tooltip: S.r(lang, 'search'),
        onPressed: () => push(context, const SearchScreen()));
  }
}
