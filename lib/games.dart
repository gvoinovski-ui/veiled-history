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
  search('Word search', 'Find the case words. Tap the first and last letter of each.'),
  sleuth('Word sleuth', 'Deduce the missing word. ● right place, ○ wrong place.'),
  riddle('Riddle', 'Each line stands for one letter of the answer.'),
  trio('The complete works', 'One letter completes each group. Together they spell a word.'),
  pairs('Two’s company', 'Join the halves to rebuild four words. Tap two pieces.'),
  story('Story crossword', 'Fill the gaps in order.'),
  lines('Tangled lines', 'Follow each trail. Pick the word that ends at the numbered point.'),
  cogs('Wheels and cogs', 'The first cog turns clockwise. Which way does the last one turn?');

  const Mode(this.name, this.task);
  final String name, task;
}

List<Mode> plan(Chapter c) =>
    ([...Mode.values]..shuffle(math.Random(c.seed))).take(c.slots).toList();

String discovery(Chapter c, Mode m) => '${c.title} • ${c.date}\n\n${c.note}';

const pool = ['TEMPLE', 'JEWEL', 'JUNGLE', 'QUEST', 'SQUARE', 'ANTIQUE', 'SPHINX',
  'AXE', 'EXCAVATE', 'ZIGZAG', 'BRONZE', 'LIZARD', 'KING', 'MASK', 'BOOK', 'VAULT',
  'CAVE', 'VIPER', 'PYRAMID', 'COMPASS', 'LANTERN', 'IDOL', 'RUBY', 'WHIP',
  'SCROLL', 'TORCH', 'GOLD', 'FLAG', 'DUST', 'MAJOR'];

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
  late final answer = c.focus.toUpperCase();
  late final words = c.words.map((w) => w.toUpperCase()).toList();
  late final blanks = (c.note.split(RegExp(r'[^A-Za-z]+'))
          .where((w) => w.length > 5).toSet().toList()..shuffle(math.Random(c.seed)))
      .take(3).toList()
    ..sort((a, b) => c.note.indexOf(a).compareTo(c.note.indexOf(b)));
  final input = TextEditingController();
  final guesses = <String>[];
  final done = <int>{};
  int? picked;
  int round = 0;
  bool hint = false;
  String message = '';

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  List<T> mixed<T>(List<T> l, [int salt = 0]) =>
      [...l]..shuffle(math.Random(c.seed + salt));

  Widget button(String text, VoidCallback? tap, {String? id, bool on = false}) =>
      OutlinedButton(
          key: id == null ? null : ValueKey(id),
          style: OutlinedButton.styleFrom(backgroundColor: on ? const Color(0xff604523) : null),
          onPressed: tap,
          child: Text(text));

  void check(bool right) => setState(() {
        message = right ? '' : 'Not quite. Try again.';
        if (right) widget.solve();
      });

  Widget typed() => entry(input, answer.length, (v) {
        setState(() => guesses.add(v));
        check(v == answer);
      });

  String score(String g) {
    final left = answer.split('');
    var exact = 0, common = 0;
    for (var i = 0; i < g.length; i++) {
      if (g[i] == answer[i]) exact++;
      if (left.remove(g[i])) common++;
    }
    return '${'●' * exact}${'○' * (common - exact)}';
  }

  String riddleLine(int i) {
    final letter = answer[i];
    final yes = mixed(pool.where((w) => w.contains(letter)).toList(), i).first;
    final no = mixed(pool.where((w) => !w.contains(letter)).toList(), i).first;
    return 'Letter ${i + 1} is in $yes but not in $no.';
  }

  String trioLine(int i) => mixed(pool.where((w) => w.contains(answer[i])).toList(), i)
      .take(3)
      .map((w) => w.replaceFirst(answer[i], '_'))
      .join('   ');

  String get gapped {
    var text = c.note;
    for (var i = round; i < blanks.length; i++) {
      text = text.replaceFirst(blanks[i], '__(${i + 1})__');
    }
    return text;
  }

  List<Widget> pairs() {
    final halves = mixed([
      for (var i = 0; i < words.length; i++) ...[
        (i, 0, words[i].substring(0, words[i].length ~/ 2)),
        (i, 1, words[i].substring(words[i].length ~/ 2))
      ]
    ]);
    return [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var k = 0; k < halves.length; k++)
          button(
              halves[k].$3,
              done.contains(k)
                  ? null
                  : () => setState(() {
                        if (picked == null || picked == k) {
                          picked = k;
                          return;
                        }
                        final a = halves[picked!], b = halves[k];
                        final joined = a.$2 == 0 ? a.$3 + b.$3 : b.$3 + a.$3;
                        if (words.contains(joined)) done.addAll([picked!, k]);
                        picked = null;
                        if (done.length == halves.length) widget.solve();
                      }),
              id: 'half$k',
              on: picked == k)
      ])
    ];
  }

  List<Widget> trails() {
    final ends = mixed([0, 1, 2, 3], 5);
    return [
      for (var i = 0; i < 4; i++) Text('${'ABCD'[i]} = ${words[i]}'),
      SizedBox(
          height: 260,
          width: double.infinity,
          child: CustomPaint(painter: Tangle(ends, c.seed))),
      Text('Words start at the left in the order listed. Which ends at ${round + 1}?'),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < 4; i++)
          button('ABCD'[i], () {
            if (ends[i] != round) return check(false);
            setState(() {
              round++;
              message = '';
              if (round == 4) widget.solve();
            });
          }, id: 'trail$i')
      ])
    ];
  }

  List<Widget> body() => switch (widget.mode) {
        Mode.search => [Hunt(words: words, onDone: widget.solve)],
        Mode.sleuth => [
            Text(c.note.replaceFirst(c.focus, '_ ' * answer.length)),
            for (final g in guesses) tablet('$g  ${score(g)}'),
            typed()
          ],
        Mode.riddle => [
            for (var i = 0; i < answer.length; i++) Text(riddleLine(i)),
            typed()
          ],
        Mode.trio => [
            for (var i = 0; i < answer.length; i++) tablet(trioLine(i)),
            typed()
          ],
        Mode.pairs => pairs(),
        Mode.story => [
            Text(gapped),
            Wrap(spacing: 8, children: [
              for (final w in mixed(blanks, 3))
                button(w, () {
                  if (w != blanks[round]) return check(false);
                  setState(() {
                    round++;
                    message = '';
                    if (round == blanks.length) widget.solve();
                  });
                }, id: 'story$w')
            ])
          ],
        Mode.lines => trails(),
        Mode.cogs => [
            Text('${3 + (c.seed + round) % 5} cogs mesh in a row. Gate ${round + 1} of 3.'),
            Wrap(spacing: 8, children: [
              for (final turn in [0, 1])
                button(turn == 0 ? 'Clockwise' : 'Anticlockwise', () {
                  if ((3 + (c.seed + round) % 5 - 1) % 2 != turn) return check(false);
                  setState(() {
                    round++;
                    message = '';
                    if (round == 3) widget.solve();
                  });
                }, id: 'turn$turn')
            ])
          ]
      };

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.mode.task, style: const TextStyle(color: gold)),
        const SizedBox(height: 12),
        ...body(),
        Text(message),
        TextButton(
            onPressed: () => setState(() => hint = !hint),
            child: Text(hint ? 'Hide hint' : 'Show hint')),
        if (hint)
          Text(switch (widget.mode) {
            Mode.sleuth || Mode.riddle || Mode.trio => 'The word is $answer.',
            Mode.cogs => 'Neighbouring cogs turn in opposite directions.',
            _ => c.note
          })
      ]);
}

class Tangle extends CustomPainter {
  Tangle(this.ends, this.seed);
  final List<int> ends;
  final int seed;
  @override
  void paint(Canvas canvas, Size s) {
    final r = math.Random(seed);
    for (var i = 0; i < 4; i++) {
      final a = s.height * (i + .5) / 4, b = s.height * (ends[i] + .5) / 4;
      canvas.drawPath(
          Path()
            ..moveTo(24, a)
            ..cubicTo(s.width * .7, r.nextDouble() * s.height, s.width * .3,
                r.nextDouble() * s.height, s.width - 24, b),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xffecdbb2));
    }
    for (var i = 0; i < 4; i++) {
      for (final (text, x) in [('${'ABCD'[i]}', 4.0), ('${i + 1}', s.width - 14)]) {
        (TextPainter(
                text: TextSpan(text: text, style: const TextStyle(color: gold, fontSize: 18)),
                textDirection: TextDirection.ltr)
              ..layout())
            .paint(canvas, Offset(x, s.height * (i + .5) / 4 - 12));
      }
    }
  }

  @override
  bool shouldRepaint(Tangle old) => false;
}
