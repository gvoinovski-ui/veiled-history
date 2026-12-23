part of 'main.dart';

class Chamber extends StatelessWidget {
  const Chamber({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Puzzle chamber')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        for (final (name, hint, game) in <(String, String, Widget)>[
          ('The cipher idol', 'Deduce the four-letter word', const Sleuth()),
          ('Stairs to the tomb', 'Change one letter per step', const Ladder()),
          ('The buried inscription', 'Find the hidden words', const Hunt()),
        ])
          Card(
              color: const Color(0xff3a2716),
              child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CustomPaint(size: Size.square(48), painter: Rose()),
                  title: Text(name, style: const TextStyle(fontFamily: 'Cinzel', color: gold)),
                  subtitle: Text(hint),
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => Scaffold(
                          appBar: AppBar(title: Text(name)),
                          body: SafeArea(child: SingleChildScrollView(
                              padding: const EdgeInsets.all(18), child: game)))))))
      ]));
}

Widget tablet(String s, {bool lit = false}) => Container(
    margin: const EdgeInsets.all(3),
    padding: const EdgeInsets.all(12),
    color: lit ? gold : const Color(0xffecdbb2),
    child: Text(s, textAlign: TextAlign.center,
        style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, color: Color(0xff352617))));

Widget entry(TextEditingController input, int length, ValueChanged<String> send) => TextField(
    controller: input,
    maxLength: length,
    autocorrect: false,
    textCapitalization: TextCapitalization.characters,
    decoration: const InputDecoration(labelText: 'Type a word and press done'),
    onSubmitted: (v) {
      if (v.length != length) return;
      send(v.toUpperCase());
      input.clear();
    });

class Sleuth extends StatefulWidget {
  const Sleuth({super.key});
  @override
  State<Sleuth> createState() => _SleuthState();
}

class _SleuthState extends State<Sleuth> {
  static const secret = 'GOLD';
  final guesses = ['GATE', 'DUST', 'LOOT', 'FLAG'];
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  String score(String g) {
    var exact = 0, common = 0;
    for (var i = 0; i < 4; i++) {
      if (g[i] == secret[i]) exact++;
      if (g.contains(secret[i])) common++;
    }
    return '${'●' * exact}${'○' * (common - exact)}';
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('The word has four different letters. ● right letter and place. ○ right letter, wrong place.'),
        for (final g in guesses) tablet('$g   ${score(g)}', lit: g == secret),
        if (guesses.contains(secret))
          const Text('The idol turns. The door is open.')
        else
          entry(input, 4, (v) => setState(() => guesses.add(v)))
      ]);
}

class Ladder extends StatefulWidget {
  const Ladder({super.key});
  @override
  State<Ladder> createState() => _LadderState();
}

class _LadderState extends State<Ladder> {
  static const rungs = ['LAMP', 'LIMP', 'LIME', 'TIME', 'TOME', 'TOMB'];
  int step = 1;
  String message = '';
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('Climb from LAMP to TOMB. The clues are out of order:\n\n'
            '• A heavy old book\n• Walk unevenly\n• A clock measures it\n• A green citrus fruit'),
        for (final r in rungs.take(step)) tablet(r),
        if (step < 5) ...[
          tablet('? ? ? ?'),
          entry(input, 4, (v) => setState(() {
                if (v == rungs[step]) {
                  step++;
                  message = '';
                } else {
                  message = 'That step crumbles. Try again.';
                }
              })),
          Text(message)
        ],
        tablet('TOMB', lit: step == 5)
      ]);
}

class Hunt extends StatefulWidget {
  const Hunt({this.words = const ['TEMPLE', 'RELIC', 'TORCH', 'CRYPT', 'IDOL', 'MAP'], this.onDone, super.key});
  final List<String> words;
  final VoidCallback? onDone;
  @override
  State<Hunt> createState() => _HuntState();
}

class _HuntState extends State<Hunt> {
  List<String> get words => widget.words;
  late final n = words.fold(8, (m, w) => math.max(m, w.length));
  late final grid = List.filled(n * n, '');
  final found = <String>{};
  final lit = <int>{};
  int? start;

  @override
  void initState() {
    super.initState();
    final r = math.Random(7);
    for (final w in words) {
      while (true) {
        final (dx, dy) = [(1, 0), (0, 1), (1, 1)][r.nextInt(3)];
        final x = r.nextInt(n - dx * (w.length - 1));
        final y = r.nextInt(n - dy * (w.length - 1));
        final cells = [for (var i = 0; i < w.length; i++) (y + dy * i) * n + x + dx * i];
        if (List.generate(w.length, (i) => i)
            .any((i) => grid[cells[i]] != '' && grid[cells[i]] != w[i])) continue;
        for (var i = 0; i < w.length; i++) {
          grid[cells[i]] = w[i];
        }
        break;
      }
    }
    for (var i = 0; i < grid.length; i++) {
      if (grid[i] == '') grid[i] = 'BFGHJKNQSUVWXZ'[r.nextInt(14)];
    }
  }

  void tap(int end) => setState(() {
        if (start == null) {
          start = end;
          return;
        }
        final a = start!;
        start = null;
        final dx = end % n - a % n, dy = end ~/ n - a ~/ n;
        if (dx != 0 && dy != 0 && dx.abs() != dy.abs()) return;
        final length = math.max(dx.abs(), dy.abs());
        final cells = [for (var i = 0; i <= length; i++) a + i * (dy.sign * n + dx.sign)];
        final text = cells.map((i) => grid[i]).join();
        final before = found.length;
        for (final w in words) {
          if (text == w || text.split('').reversed.join() == w) {
            found.add(w);
            lit.addAll(cells);
          }
        }
        if (found.length == words.toSet().length && found.length > before) {
          widget.onDone?.call();
        }
      });

  @override
  Widget build(BuildContext context) => Column(children: [
        const Text('Tap the first and last letter of each word.'),
        GridView.count(
            crossAxisCount: n,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < n * n; i++)
                GestureDetector(
                    onTap: () => tap(i),
                    child: FittedBox(child: tablet(grid[i], lit: lit.contains(i) || start == i)))
            ]),
        Wrap(spacing: 12, children: [
          for (final w in words)
            Text(w, style: TextStyle(
                fontSize: 18,
                decoration: found.contains(w) ? TextDecoration.lineThrough : null))
        ]),
        if (found.length == words.toSet().length) const Text('Inscription recovered!')
      ]);
}
