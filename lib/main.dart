import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'expedition.dart';

const gold = Color(0xffe7bc78);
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
  Chapter(Map<String, dynamic> m)
      : id = m['id'],
        title = m['title'],
        place = m['place'],
        question = m['question'],
        category = m['category'],
        year = m['year'],
        slots = m['puzzleSlots'];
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
          scaffoldBackgroundColor: const Color(0xff151310),
          colorScheme: ColorScheme.fromSeed(
              seedColor: gold, brightness: Brightness.dark)),
      home: Expedition(cases));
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
    if (c.id == 'gobekli') {
      Navigator.pop(context);
      return;
    }
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CHAPTER $index   /   ${c.era.toUpperCase()}',
                          style:
                              const TextStyle(color: gold, letterSpacing: 1.5)),
                      const SizedBox(height: 14),
                      Text(c.title,
                          style: const TextStyle(
                              fontFamily: 'serif', fontSize: 31)),
                      Text('${c.date}  ·  ${c.place}'),
                      const Divider(height: 36),
                      Text(c.question,
                          style: const TextStyle(fontSize: 19, height: 1.5)),
                      const SizedBox(height: 24),
                      Text('${c.slots} puzzles planned',
                          style: const TextStyle(color: gold)),
                      const SizedBox(height: 12),
                      Text({
                        'Documented':
                            'Records support the central event. Individual motives may still be disputed.',
                        'Legend':
                            'A popular story grew around this event. Its central claim lacks reliable support.',
                        'Disputed':
                            'Evidence leaves part of this story unresolved. The proposed conspiracy is unproven.',
                        'Debunked':
                            'Evidence contradicts the central claim. This case explores how it spread.'
                      }[c.category]!),
                      const SizedBox(height: 16),
                      OutlinedButton(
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
                                        '${c.date} · ${c.place}\n${c.category}'),
                                    trailing: Icon(c.id == "gobekli"
                                        ? Icons.play_circle_outline
                                        : Icons.chevron_right),
                                    onTap: () => open(c, n + 1));
                              })
                        ])))));
  }
}
