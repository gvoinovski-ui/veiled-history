part of 'main.dart';

/// Index of the first unsolved case. Everything after it is locked.
int frontier(List<Chapter> cases) {
  final i = cases.indexWhere((c) => c.saved < c.slots);
  return i < 0 ? cases.length - 1 : i;
}

const explorers = [
  ('Mira', Color(0xff8a5a2b), Color(0xff4f6b45), Color(0xffc98d62)),
  ('Tomas', Color(0xff5b3a22), Color(0xff9c6b3a), Color(0xffe4b08a)),
  ('Ayo', Color(0xffd8c28f), Color(0xff8b3a2b), Color(0xff8a5a3c)),
  ('Lena', Color(0xff2f4a55), Color(0xffb08a4a), Color(0xffefc7a2)),
];

class Explorer extends CustomPainter {
  const Explorer(this.who);
  final int who;
  @override
  void paint(Canvas c, Size s) {
    final (_, hat, coat, skin) = explorers[who];
    c.scale(s.width / 40, s.height / 56);
    void box(double x, double y, double w, double h, Color color) => c.drawRRect(
        RRect.fromLTRBR(x, y, x + w, y + h, const Radius.circular(3)),
        Paint()..color = color);
    box(12, 42, 6, 14, const Color(0xff3b2a18));
    box(22, 42, 6, 14, const Color(0xff3b2a18));
    box(9, 26, 22, 20, coat);
    c.drawLine(const Offset(11, 27), const Offset(29, 44),
        Paint()..color = const Color(0xff2a1a0c)..strokeWidth = 3);
    box(26, 38, 10, 10, const Color(0xff6e4a24));
    c.drawCircle(const Offset(20, 18), 10, Paint()..color = skin);
    for (final x in [16.0, 24.0]) {
      c.drawCircle(Offset(x, 18), 1.4, Paint()..color = Colors.black);
    }
    box(11, 3, 18, 11, hat);
    box(4, 11, 32, 4, hat);
  }

  @override
  bool shouldRepaint(Explorer old) => old.who != who;
}

class Road extends CustomPainter {
  const Road(this.below, this.here, this.above, this.open);
  final double below, here, above;
  final bool open;
  @override
  void paint(Canvas c, Size s) {
    final path = Path()
      ..moveTo(s.width * (below + here) / 2, s.height)
      ..quadraticBezierTo(s.width * here, s.height / 2, s.width * (here + above) / 2, 0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = open ? gold : Colors.white24;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 18) {
        c.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(Road old) => old.open != open;
}

class WorldMap extends StatefulWidget {
  const WorldMap(this.cases, {super.key});
  final List<Chapter> cases;
  @override
  State<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends State<WorldMap> {
  static const step = 130.0;
  late int at = frontier(widget.cases), from = at;
  late final scroll = ScrollController(initialScrollOffset: math.max(0.0, at * step - 200));
  int get who => (progress?.getInt('explorer') ?? 0) % explorers.length;
  double x(int i) => .5 + .28 * math.sin(i * 1.3);

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> visit(int i) async {
    if (i > frontier(widget.cases)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('This trail is sealed. Solve the earlier cases first.')));
      return;
    }
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => Trail(widget.cases, start: i)));
    if (!mounted) return;
    setState(() {
      from = at;
      at = frontier(widget.cases);
    });
    if (scroll.hasClients && at != from) {
      scroll.animateTo(math.max(0.0, at * step - 200),
          duration: const Duration(milliseconds: 1200), curve: Curves.easeInOut);
    }
  }

  Future<void> archive() async {
    final n = await Navigator.push<int>(context,
        MaterialPageRoute(builder: (_) => Timeline(widget.cases)));
    if (mounted && n != null) visit(n);
  }

  void choose() => showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
          child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                for (var i = 0; i < explorers.length; i++)
                  InkWell(
                      onTap: () async {
                        await progress?.setInt('explorer', i);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) setState(() {});
                      },
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        CustomPaint(size: const Size(50, 70), painter: Explorer(i)),
                        Text(explorers[i].$1)
                      ]))
              ]))));

  Widget stop(int i, double width) {
    final c = widget.cases[i], open = i <= at, done = c.saved == c.slots;
    final last = widget.cases.length - 1;
    return SizedBox(
        height: step,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: CustomPaint(
                  painter: Road(x(math.max(0, i - 1)), x(i), x(math.min(last, i + 1)), open))),
          Positioned(
              left: width * x(i) - 36,
              top: 29,
              child: GestureDetector(
                  key: ValueKey('stop$i'),
                  onTap: () => visit(i),
                  child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: open ? gold : Colors.white24, width: 4),
                          image: DecorationImage(
                              image: AssetImage(c.scene),
                              fit: BoxFit.cover,
                              colorFilter: open ? null : const ColorFilter.mode(Color(0xd91a120b), BlendMode.srcATop))),
                      child: !open || done ? Icon(done ? Icons.verified : Icons.lock, color: gold, size: 30) : null))),
          Positioned(
              left: x(i) > .5 ? 12 : null,
              right: x(i) > .5 ? null : 12,
              top: 44,
              width: width * .3,
              child: Text(open ? '${i + 1}. ${c.title}' : 'Case ${i + 1}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Cinzel', fontSize: 13))),
          if (i == at)
            TweenAnimationBuilder<double>(
                key: ValueKey(at),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1600),
                curve: Curves.easeInOut,
                builder: (_, t, child) {
                  final start = from == at ? math.max(0, at - 1) : from;
                  final dx = (x(start) - x(i)) * width * (1 - t);
                  return Positioned(
                      left: width * x(i) - 20 + dx,
                      top: 6 + (i - start) * step * (1 - t) - 8 * math.sin(t * math.pi * 6).abs(),
                      child: child!);
                },
                child: IgnorePointer(
                    child: CustomPaint(size: const Size(40, 56), painter: Explorer(who))))
        ]));
  }

  @override
  Widget build(BuildContext context) {
    final solved = widget.cases.fold(0, (n, c) => n + c.saved);
    return Scaffold(
        appBar: AppBar(title: Text('Relics: $solved', style: const TextStyle(fontFamily: 'Cinzel')), actions: [
          IconButton(tooltip: 'Choose explorer', onPressed: choose, icon: const Icon(Icons.person)),
          IconButton(tooltip: 'Case archive', onPressed: archive, icon: const Icon(Icons.menu_book_outlined))
        ]),
        body: Stack(children: [
          const Positioned.fill(child: CustomPaint(painter: MapPaper())),
          SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: LayoutBuilder(
                          builder: (_, box) => ListView.builder(
                              controller: scroll,
                              reverse: true,
                              itemExtent: step,
                              itemCount: widget.cases.length,
                              itemBuilder: (_, i) => stop(i, box.maxWidth))))))
        ]));
  }
}
