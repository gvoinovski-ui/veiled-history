part of 'main.dart';

const verdict = {
  'Legend':
      'A real place or person can anchor a legend. The extraordinary part of this story still needs independent evidence.',
  'Debunked':
      'The central allegation conflicts with the historical or physical evidence. Its repetition tells us how the story spread.',
  'Documented':
      'The central event is supported by records. That leaves room for debate about individual motives and later interpretations.',
  'Disputed':
      'The record leaves an important question open. A gap in the evidence cannot establish that people acted together in secret.'
};

enum Mode {
  relief('Fractured scene',
      'Tap a tile touching the gap. Restore this adventure illustration using the matching edges.'),
  letters('Lost word',
      'Rebuild the missing word in the field note. Tap letters in order.'),
  pieces('Torn dispatch',
      'Tap the strips in reading order to reconstruct the archivist’s note.'),
  memory('Paired clues',
      'Turn over two cards at a time. Match every pair of words from this investigation.'),
  files('Archive solitaire',
      'Clear the three stacks. Pick an exposed card, then file it under the right heading.'),
  timeline('Through the ages',
      'Tap the three files from earliest to latest. Larger BCE years come first.'),
  blocks('Carved fragments',
      'Join the letter blocks in order to restore the missing word.'),
  evidence('The final exhibit',
      'Which of these archive extracts belongs to your investigation? Read the question and select one.');

  const Mode(this.name, this.task);
  final String name, task;
}

List<Mode> plan(Chapter c) {
  final rand = math.Random(c.seed);
  final opening = [Mode.memory, Mode.relief, Mode.timeline]..shuffle(rand);
  final middle = [Mode.letters, Mode.blocks]..shuffle(rand);
  final late = [Mode.files, Mode.pieces]..shuffle(rand);
  return [
    opening.first,
    middle.first,
    late.first,
    if (c.slots == 5) opening.last,
    Mode.evidence
  ];
}

String discovery(Chapter c, Mode m) => switch (m) {
      Mode.letters ||
      Mode.blocks =>
        'Recovered word • ${c.focus}\n\n${c.note.split('. ').first.replaceFirst(RegExp(r'[.]$'), '')}.',
      Mode.timeline =>
        '${c.date} • ${c.title}. The date marks the subject or disclosure. Some theories appeared much later.',
      Mode.memory => 'Index terms • ${c.words.join(' / ')}\n\n${c.question}',
      Mode.relief =>
        'Scene filed under ${c.place}. This illustration sets the mood. Treat only the historical record as evidence.',
      Mode.files => '${c.place} • ${c.date}\n\n${c.title}\n${c.question}',
      Mode.pieces => c.note,
      Mode.evidence => '${c.category} • ${c.note}'
    };

List<String> scrambled(List<String> source, int seed) {
  final result = [...source]..shuffle(math.Random(seed));
  if (result.join() == source.join()) {
    result.add(result.removeAt(0));
  }
  return result;
}

List<String> parts(Chapter c, Mode mode) {
  final key = c.focus.toUpperCase();
  if (mode == Mode.letters) return key.split('');
  if (mode == Mode.blocks)
    return RegExp('.{1,2}').allMatches(key).map((m) => m[0]!).toList();
  final words = c.note.split(' ');
  final step = (words.length / 5).ceil();
  return [
    for (int i = 0; i < words.length; i += step)
      words.skip(i).take(step).join(' ')
  ];
}

List<int> moves(int start) => [
      for (int i = 0; i < 9; i++)
        if ((start ~/ 3 - i ~/ 3).abs() + (start % 3 - i % 3).abs() == 1) i
    ];
List<int> scrambleMoves(int seed) {
  final random = math.Random(seed);
  final result = [8];
  for (int i = 0; i < 7 + seed % 6; i++) {
    final options = moves(result.last);
    if (result.length > 1) options.remove(result[result.length - 2]);
    result.add(options[random.nextInt(options.length)]);
  }
  return result;
}

void slideTile(List<int> tiles, int i) {
  final empty = tiles.indexOf(8);
  if (!moves(empty).contains(i)) return;
  tiles[empty] = tiles[i];
  tiles[i] = 8;
}

List<Chapter> neighbors(Chapter c, List<Chapter> cases) {
  final others = [...cases]..shuffle(math.Random(c.seed));
  final eraFiles = others.where((e) => e.era == c.era);

  final result = [c];
  for (final other in eraFiles.followedBy(others)) {
    if (other.note.isNotEmpty &&
        result.every((e) => e.year != other.year && e.place != other.place))
      result.add(other);
    if (result.length == 3) break;
  }
  return result..sort((a, b) => a.year.compareTo(b.year));
}

class Game extends StatefulWidget {
  final Chapter c;
  final Mode mode;
  final List<Chapter> cases;
  final VoidCallback solve;
  const Game(this.c, this.mode, this.cases, this.solve, {super.key});
  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  Chapter get c => widget.c;
  Mode get mode => widget.mode;
  late final files = neighbors(c, widget.cases);
  late final target = parts(c, mode);
  late final bits = scrambled(target, c.seed);
  late final deck = scrambled([...c.words, ...c.words], c.seed);
  late final order = ([0, 1, 2]..shuffle(math.Random(c.seed + 13)));
  late final stacks = List.generate(3,
      (i) => [i, (i + 1) % 3, (i + 2) % 3]..shuffle(math.Random(c.seed + i)));
  late final tiles = List.generate(9, (i) => i);
  final chosen = <int>[], matched = <int>{};
  int? selected;
  bool hint = false;
  String feedback = '';
  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    hint = false;
    feedback = '';
    chosen.clear();
    matched.clear();
    selected = null;
    if (mode == Mode.relief) {
      for (int i = 0; i < 9; i++) {
        tiles[i] = i;
      }
      for (final m in scrambleMoves(c.seed).skip(1)) {
        slideTile(tiles, m);
      }
    }
  }

  Widget choice(String s, VoidCallback? fn, {bool on = false, String? id}) =>
      OutlinedButton(
          key: id == null ? null : ValueKey(id),
          style: OutlinedButton.styleFrom(
              backgroundColor: on ? gold : const Color(0xff3b2a18),
              foregroundColor: on ? Colors.black : const Color(0xffffe0ab),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              side: BorderSide(color: on ? gold : const Color(0xff86724e))),
          onPressed: fn,
          child: Text(s, textAlign: TextAlign.center));
  Widget line(String s) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text(s,
          style: const TextStyle(
              fontSize: 17, height: 1.4, color: Color(0xfff3e4cc))));
  String get sep => mode == Mode.pieces ? ' ' : '';
  String get assembled => chosen.map((i) => bits[i]).join(sep);
  void pick(int i) => setState(() {
        feedback = '';
        chosen.add(i);
        if (chosen.length == bits.length) {
          if (assembled == target.join(sep)) {
            widget.solve();
          } else {
            feedback = 'That order doesn’t fit. Undo or reset to try again.';
          }
        }
      });
  List<Widget> fragments() => [
        if (mode != Mode.pieces) line(c.note.replaceFirst(c.focus, '______')),
        Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xffefdbb3),
            child: Text(assembled.isEmpty ? '…' : assembled,
                style: TextStyle(
                    fontSize: mode == Mode.pieces ? 17 : 22,
                    color: Colors.black87,
                    fontFamily: 'serif',
                    letterSpacing: mode == Mode.pieces ? 0 : 2))),
        const SizedBox(height: 14),
        Wrap(
            alignment: WrapAlignment.center,
            runSpacing: 7,
            spacing: 7,
            children: [
              for (int i = 0; i < bits.length; i++)
                choice(bits[i], chosen.contains(i) ? null : () => pick(i),
                    id: 'piece$i')
            ]),
        TextButton(
            onPressed: chosen.isEmpty
                ? null
                : () => setState(() {
                      chosen.removeLast();
                      feedback = '';
                    }),
            child: const Text('Undo'))
      ];
  List<Widget> memory() => [
        for (int j = 0; j < 4; j++)
          Row(children: [
            for (int i = j * 2; i < j * 2 + 2; i++)
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: choice(
                          matched.contains(i) || chosen.contains(i)
                              ? deck[i]
                              : '◆',
                          matched.contains(i) || chosen.contains(i)
                              ? null
                              : () => setState(() {
                                    if (chosen.length == 2) chosen.clear();
                                    chosen.add(i);
                                    if (chosen.length == 2 &&
                                        deck[chosen.first] ==
                                            deck[chosen.last]) {
                                      matched.addAll(chosen);
                                      chosen.clear();
                                      if (matched.length == 8) widget.solve();
                                    }
                                  }),
                          on: chosen.contains(i),
                          id: 'pair$i')))
          ]),
        line('${matched.length ~/ 2} / 4 pairs')
      ];
  List<Widget> slider() => [
        AspectRatio(
            aspectRatio: 1,
            child: Column(children: [
              for (int j = 0; j < 3; j++)
                Expanded(
                    child: Row(children: [
                  for (int i = j * 3; i < j * 3 + 3; i++)
                    Expanded(
                        child: GestureDetector(
                            key: ValueKey('square$i'),
                            onTap: () => setState(() {
                                  slideTile(tiles, i);
                                  if (tiles.join() == '012345678')
                                    widget.solve();
                                }),
                            child: Container(
                                margin: const EdgeInsets.all(1),
                                color: Colors.black38,
                                child: tiles[i] == 8
                                    ? const SizedBox.expand()
                                    : ClipRect(
                                        child: FractionallySizedBox(
                                            widthFactor: 3,
                                            heightFactor: 3,
                                            alignment: Alignment(
                                                tiles[i] % 3 - 1.0,
                                                tiles[i] ~/ 3 - 1.0),
                                            child: Image.asset(c.scene,
                                                fit: BoxFit.fill))))))
                ]))
            ])),
        if (hint) Image.asset(c.scene, height: 160)
      ];
  List<Widget> filing() => [
        for (int i = 0; i < 3; i++) ...[
          if (chosen.where((e) => e == i).length < 3)
            choice(
                '${3 - chosen.where((e) => e == i).length} left   ·   ${[
                  files[order[i]].place,
                  files[order[i]].date,
                  files[order[i]].title
                ][stacks[i][chosen.where((e) => e == i).length]]}',
                () => setState(() => selected = i),
                on: selected == i,
                id: 'stack$i'),
          const SizedBox(height: 6)
        ],
        const Divider(),
        for (int i = 0; i < 3; i++)
          choice(
              ['Location', 'Date', 'Case title'][i],
              selected == null
                  ? null
                  : () => setState(() {
                        final n = selected!;
                        if (stacks[n][chosen.where((e) => e == n).length] !=
                            i) {
                          feedback = 'Try another heading.';
                          return;
                        }
                        chosen.add(n);
                        selected = null;
                        feedback = '';
                        if (chosen.length == 9) widget.solve();
                      }),
              id: 'tray$i')
      ];
  List<Widget> options() => [
        if (mode == Mode.evidence) line(c.question),
        for (final i in order) ...[
          choice(
              mode == Mode.timeline
                  ? '${files[i].date}   ·   ${files[i].title}'
                  : files[i].note,
              chosen.contains(i)
                  ? null
                  : () => setState(() {
                        if (mode == Mode.evidence) {
                          if (files[i].id == c.id) {
                            widget.solve();
                          } else {
                            feedback =
                                'This belongs to “${files[i].title}”. Try again.';
                            chosen.add(i);
                          }
                        } else if (i != chosen.length) {
                          feedback = 'Look for an earlier date.';
                        } else {
                          chosen.add(i);
                          feedback = '';
                          if (chosen.length == 3) widget.solve();
                        }
                      }),
              id: 'option$i'),
          const SizedBox(height: 8)
        ]
      ];
  String get help => switch (mode) {
        Mode.memory => deck.join('   •   '),
        Mode.files =>
          'Look for a year, a place name or a chapter title on each card.',
        Mode.timeline => 'First file • ${files.first.title}',
        Mode.evidence => 'Look for “${c.focus}”.',
        Mode.relief =>
          'After a reset, tap these squares in order, counting from the top left across each row. ${scrambleMoves(c.seed).reversed.skip(1).map((n) => n + 1).join(' → ')}',
        _ => target.join(sep)
      };
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        line(mode.task),
        ...switch (mode) {
          Mode.relief => slider(),
          Mode.memory => memory(),
          Mode.files => filing(),
          Mode.timeline || Mode.evidence => options(),
          _ => fragments()
        },
        if (feedback.isNotEmpty) line(feedback),
        Wrap(alignment: WrapAlignment.spaceBetween, children: [
          TextButton(
              onPressed: () => setState(() => hint = !hint),
              child: Text(hint ? 'Hide hint' : 'Show hint')),
          TextButton(
              onPressed: () => setState(reset),
              child: const Text('Reset puzzle'))
        ]),
        if (hint) line(help)
      ]);
}
