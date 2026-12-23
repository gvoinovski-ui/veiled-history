import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
part 'expedition.dart';
part 'trail.dart';
part 'games.dart';
part 'juice.dart';
part 'world.dart';
part 'chamber.dart';

const gold = Color(0xffe0a94a);
const eras = [
  'All eras',
  'Antiquity',
  '500–1499',
  '1500–1799',
  '1800–1899',
  '1900–1945',
  '1946–1999',
  '2000 onward'
];
const kinds = ['All cases', 'Documented', 'Disputed', 'Legend', 'Debunked'];

class Chapter {
  final String id, title, place, question, category;
  final int year, slots;
  final String note, focus;
  final List<String> words;
  int get seed => id.codeUnits.fold(1, (v, i) => (v * 31 + i) % 1000003);
  String get key => '$id.completed';
  int get saved => (progress?.getInt(key) ?? 0).clamp(0, slots);
  String get scene {
    if (id == 'gobekli') return _site;
    int n = year < 1900 ? 4 : 8;
    if (year < 500 &&
        ['Rome', 'Greece', 'Athens', 'Sparta', 'Macedonia', 'Antioch']
            .contains(place)) n = 2;
    if (year >= 500 &&
        year < 1550 &&
        [
          'England',
          'France',
          'Scotland',
          'Portugal',
          'Constantinople',
          'Venice',
          'Canterbury',
          'Tyre',
          'Italy',
          'Rome',
          'Normandy',
          'Aachen',
          'Sicily'
        ].contains(place)) n = 3;
    if (year >= 1750 &&
        year < 1950 &&
        [
          'England',
          'Britain',
          'London',
          'United Kingdom',
          'Scotland',
          'France',
          'Paris',
          'Germany',
          'Chicago',
          'New York',
          'Austria',
          'Russia'
        ].contains(place)) n = 6;
    if (id == 'stonehenge') n = 0;
    if ([
      'titanic',
      'celeste',
      'franklin',
      'columbus',
      'white',
      'tea',
      'rainbow',
      'azorian',
      'zheng',
      'troy',
      'maine',
      'piri',
      'bermuda',
      'thera',
      'atlantis',
      'roanoke'
    ].contains(id)) n = 5;
    if ([
      'roswell',
      'area51',
      'u2',
      'flight19',
      'mh370',
      'dag',
      'highjump',
      'twa',
      'phoenix',
      'lockerbie'
    ].contains(id)) n = 7;
    if (['egypt', 'tut', 'curse', 'harem'].contains(id) || place == 'Egypt')
      n = 1;
    if (['caesar', 'nero', 'nicaea'].contains(id)) n = 2;
    return 'assets/scenes/$n.jpg';
  }

  Chapter(Map<String, dynamic> m)
      : id = m['id'],
        title = m['title'],
        place = m['place'],
        question = m['question'],
        category = m['category'],
        year = m['year'],
        slots = m['puzzleSlots'],
        note = m['note'] ??
            'People raised carved limestone pillars at this hilltop sanctuary thousands of years before writing.',
        focus = m['focus'] ?? 'pillars',
        words = List<String>.from(m['words'] ?? ['vulture', 'limestone', 'scorpion', 'enclosure']);
  String get date => year < 0 ? 'c. ${-year} BCE' : '$year CE';
  String get era => eras[
      1 + [500, 1500, 1800, 1900, 1946, 2000].where((v) => year >= v).length];
  bool matches(String term) => '$title $place $question $date'
      .toLowerCase()
      .contains(term.toLowerCase().trim());
}

Future<List<Chapter>> load() async {
  final rows =
      jsonDecode(await rootBundle.loadString('assets/chapters.json')) as List;
  return rows.map((m) => Chapter(m)).toList();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  progress = await SharedPreferences.getInstance();
  runApp(Archive(await load()));
}

class Archive extends StatelessWidget {
  final List<Chapter> cases;
  const Archive(this.cases, {super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Veiled History',
      theme: ThemeData.dark().copyWith(
          pageTransitionsTheme: const PageTransitionsTheme(builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
          }),
          elevatedButtonTheme: const ElevatedButtonThemeData(),
          scaffoldBackgroundColor: const Color(0xff1a120b),
          appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xff1a120b), foregroundColor: gold),
          outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                  foregroundColor: gold,
                  backgroundColor: const Color(0xff3b2a18),
                  elevation: 6,
                  shadowColor: Colors.black,
                  side: const BorderSide(color: gold, width: 2),
                  minimumSize: const Size(48, 48),
                  shape: BeveledRectangleBorder(
                      borderRadius: BorderRadius.circular(8)))),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  elevation: 8,
                  shadowColor: gold,
                  shape: BeveledRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  textStyle: const TextStyle(
                      fontFamily: 'Cinzel', fontWeight: FontWeight.w700))),
          textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: gold)),
          colorScheme: ColorScheme.fromSeed(
              seedColor: gold, brightness: Brightness.dark)),
      home: WorldMap(cases));
}

class Timeline extends StatefulWidget {
  final List<Chapter> cases;
  const Timeline(this.cases, {super.key});
  @override
  State<Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<Timeline> {
  String era = eras.first, kind = kinds.first, query = '';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Widget filter(
          List<String> options, String value, ValueChanged<String> update) =>
      DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: [
            for (final s in options)
              DropdownMenuItem(
                  value: s,
                  child: Text(s,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: gold, fontSize: 14)))
          ],
          onChanged: (s) => setState(() => update(s!)));
  void open(Chapter c, int index) {
    showModalBottomSheet(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                          'CASE $index     /     ${c.place}     •     ${c.date}',
                          style: const TextStyle(color: gold)),
                      const SizedBox(height: 14),
                      Text(c.title,
                          style: const TextStyle(
                              fontFamily: 'Cinzel', fontSize: 24)),
                      const SizedBox(height: 12),
                      Text(c.question),
                      const SizedBox(height: 16),
                      FilledButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.pop(context, index - 1);
                          },
                          child: Text('Open case   ·   ${c.saved}/${c.slots}')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Back to timeline'))
                    ]))));
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.cases.indexed
        .where((r) =>
            (era == eras.first || r.$2.era == era) &&
            (kind == kinds.first || r.$2.category == kind) &&
            r.$2.matches(query))
        .toList();
    return Scaffold(
        appBar: AppBar(title: const Text("Case archive")),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: CustomScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 24, 20, 10),
                              sliver: SliverList.list(children: [
                                const Text('VEILED HISTORY',
                                    style: TextStyle(
                                        color: gold,
                                        letterSpacing: 4,
                                        fontSize: 12)),
                                const Text('The timeline',
                                    style: TextStyle(
                                        fontSize: 36,
                                        fontFamily: 'serif',
                                        height: 1.6)),
                                TextField(
                                    controller: search,
                                    onChanged: (s) => setState(() => query = s),
                                    decoration: InputDecoration(
                                        prefixIcon: const Icon(Icons.search),
                                        hintText:
                                            'Search a case, place or year',
                                        suffixIcon: query.isEmpty
                                            ? null
                                            : IconButton(
                                                icon: const Icon(Icons.clear),
                                                onPressed: () {
                                                  search.clear();
                                                  setState(() => query = '');
                                                }))),
                                Row(children: [
                                  Expanded(
                                      child: filter(eras, era, (v) => era = v)),
                                  const SizedBox(width: 14),
                                  Expanded(
                                      child:
                                          filter(kinds, kind, (v) => kind = v))
                                ]),
                                Text(
                                    '${rows.length} of ${widget.cases.length} chapters',
                                    style: const TextStyle(color: gold)),
                                if (rows.isEmpty)
                                  TextButton(
                                      onPressed: () {
                                        search.clear();
                                        setState(() {
                                          era = eras.first;
                                          kind = kinds.first;
                                          query = '';
                                        });
                                      },
                                      child: const Text(
                                          'No matches · Reset filters'))
                              ])),
                          SliverList.builder(
                              itemCount: rows.length,
                              itemBuilder: (_, i) {
                                final (n, c) = rows[i];
                                return ListTile(
                                    key: ValueKey(c.id),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 8),
                                    leading: Text(
                                        (n + 1).toString().padLeft(3, '0'),
                                        style: const TextStyle(color: gold)),
                                    title: Text(c.title,
                                        style: const TextStyle(
                                            fontFamily: 'serif', fontSize: 20)),
                                    subtitle: Text(
                                        '${c.date} · ${c.place}\n${c.saved} / ${c.slots} solved'),
                                    trailing: Icon(c.saved == c.slots
                                        ? Icons.check_circle_outline
                                        : Icons.chevron_right),
                                    onTap: () => open(c, n + 1));
                              })
                        ])))));
  }
}
