part of 'main.dart';

class Trail extends StatefulWidget {
  final List<Chapter> cases;
  const Trail(this.cases, {this.start = 0, super.key});
  final int start;
  @override
  State<Trail> createState() => _TrailState();
}

class _TrailState extends State<Trail> {
  late int index = widget.start;
  @override
  Widget build(BuildContext context) => Expedition(widget.cases, index, (i) {
        setState(() => index = math.min(i, frontier(widget.cases)));
      }, key: ValueKey(index));
}

class MapPaper extends CustomPainter {
  const MapPaper();
  @override
  void paint(Canvas canvas, Size s) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = const Color(0x12f2c680);
    for (double x = 0; x < s.width; x += 39) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), ink);
    }
    for (double y = 0; y < s.height; y += 39) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), ink);
    }
    final center = Offset(s.width * .87, s.height * .68);
    for (int i = 1; i < 15; i++) {
      final outline = Path();
      for (int j = 0; j <= 160; j++) {
        final a = j * math.pi / 80,
            r = i * 17 + 12 * math.sin(a * 5 + i * .14) + 5 * math.cos(a * 11);
        final pt = center + Offset(math.cos(a) * r, math.sin(a) * r);
        if (j == 0) {
          outline.moveTo(pt.dx, pt.dy);
        } else {
          outline.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(outline, ink);
    }
  }

  @override
  bool shouldRepaint(MapPaper old) => false;
}

class Rose extends CustomPainter {
  const Rose();
  @override
  void paint(Canvas c, Size size) {
    c.translate(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final p = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke;
    c.drawCircle(Offset.zero, r - 1, p);
    c.drawCircle(Offset.zero, r * .76, p);
    for (int i = 0; i < 32; i++) {
      c.drawLine(Offset(0, -r * .77), Offset(0, -r * .94), p);
      if (i % 4 == 0) {
        final len = i % 8 == 0 ? r : r * .64;
        c.drawPath(
            Path()
              ..moveTo(0, -len)
              ..lineTo(r * .14, 0)
              ..lineTo(-r * .14, 0)
              ..close(),
            Paint()..color = gold);
        c.drawPath(
            Path()
              ..moveTo(0, -len)
              ..lineTo(r * .13, 0)
              ..lineTo(0, 0)
              ..close(),
            Paint()..color = const Color(0xff875526));
      }
      c.rotate(math.pi / 16);
    }
    c.drawCircle(
        Offset.zero, r * .13, Paint()..color = const Color(0xff9b422b));
  }

  @override
  bool shouldRepaint(Rose old) => false;
}

extension Camp on _ExpeditionState {
  String get number => (widget.index + 1).toString().padLeft(3, '0');
  Widget panel(Widget child) => Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
          color: const Color(0xffecdbb2),
          border: Border.all(color: gold, width: 2),
          borderRadius: BorderRadius.circular(5),
          boxShadow: const [
            BoxShadow(
                blurRadius: 12, color: Colors.black38, offset: Offset(0, 5))
          ]),
      child: DefaultTextStyle(
          style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 18,
              height: 1.35,
              color: Color(0xff352617)),
          child: child));
  List<Widget> camp() => [
        Row(children: [
          IconButton(
              tooltip: 'Previous case',
              onPressed: widget.index > 0
                  ? () => widget.switchTo(widget.index - 1)
                  : null,
              icon: const Icon(Icons.chevron_left)),
          Expanded(
              child: Center(
                  child: label('CASE $number   /   ${widget.cases.length}'))),
          IconButton(
              tooltip: 'Next case',
              onPressed:
                  widget.index + 1 < widget.cases.length && completed == c.slots
                      ? () => widget.switchTo(widget.index + 1)
                      : null,
              icon: const Icon(Icons.chevron_right))
        ]),
        Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: gold),
                boxShadow: const [
                  BoxShadow(color: Colors.black45, blurRadius: 16)
                ]),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(children: [
                  Positioned.fill(
                      child: Image.asset(c.scene, fit: BoxFit.cover)),
                  const Positioned.fill(
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                        Colors.transparent,
                        Color(0x440e100c),
                        Color(0xff100f09)
                      ],
                                  stops: [
                        0,
                        .4,
                        1
                      ])))),
                  const Positioned(
                      top: 14,
                      right: 14,
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: Color(0xb824180e)),
                          child: CustomPaint(
                              size: Size.square(54), painter: Rose()))),
                  Padding(
                      padding: const EdgeInsets.fromLTRB(17, 129, 17, 18),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${c.place.toUpperCase()}   •   ${c.date}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    color: Color(0xffffdfa1),
                                    shadows: [Shadow(blurRadius: 5)])),
                            const SizedBox(height: 8),
                            Text(first ? 'The buried pillars' : c.title,
                                style: const TextStyle(
                                    fontFamily: 'Cinzel',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 27,
                                    height: 1.12,
                                    color: Color(0xfffff1d4),
                                    shadows: [Shadow(blurRadius: 6)]))
                          ]))
                ]))),
        panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('FIELD BRIEF',
              style: TextStyle(
                  fontFamily: 'Cinzel',
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 2,
                  color: Color(0xff904627))),
          const SizedBox(height: 6),
          Text(first
              ? 'Who buried the pillars of Göbekli Tepe? Search for traces of a deliberate cover-up.'
              : c.question)
        ])),
        action(
            completed == c.slots
                ? 'Read the discovery'
                : completed == 0
                    ? 'Begin investigation'
                    : 'Continue investigation',
            () => enter(completed)),
        const SizedBox(height: 22),
        label('EXPEDITION LOG    /    $completed OF ${c.slots}'),
        const SizedBox(height: 10),
        Row(children: [
          for (int i = 0; i < c.slots; i++)
            Expanded(
                child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    color: i < completed ? gold : Colors.white12))
        ]),
        for (int i = 0; i < c.slots; i++)
          ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: i <= completed,
              onTap: i <= completed ? () => enter(i) : null,
              leading: Icon(
                  i < completed
                      ? Icons.check_circle_outline
                      : i == completed
                          ? Icons.explore_outlined
                          : Icons.lock_outline,
                  color: i <= completed ? gold : Colors.grey),
              title: Text(first ? _names[i] : plan(c)[i].name),
              trailing: Text(i < completed ? 'Replay' : '0${i + 1}')),
        const Divider(),
        action('Enter the puzzle chamber', () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const Chamber()))),
        TextButton.icon(
            onPressed: archive,
            icon: const Icon(Icons.map_outlined),
            label: Text(
                'Explore all cases   ·   ${widget.cases.where((e) => e.saved == e.slots).length} complete')),
        const Text(
            'Illustrated expedition scenes are fictional. Dates refer to an event, subject or disclosure.',
            style: TextStyle(color: Colors.white60, fontSize: 12))
      ];
  List<Widget> casePlay() {
    final mode = plan(c)[stage];
    return [
      label('CASE $number   /   ${stage + 1} OF ${c.slots}'),
      title(mode.name),
      if (solved) ...[
        const SizedBox(height: 18),
        const Center(
            child: CustomPaint(size: Size.square(92), painter: Rose())),
        panel(Text(discovery(c, mode))),
        label('FIELD NOTE ADDED'),
        const SizedBox(height: 18),
        action(stage == c.slots - 1 ? 'Reveal the history' : 'Next puzzle',
            () => enter(stage + 1))
      ] else ...[
        Text(c.title, style: const TextStyle(color: gold)),
        const SizedBox(height: 12),
        Game(c, mode, widget.cases, () => recordWin(),
            key: ValueKey('${c.id}:$stage'))
      ]
    ];
  }

  List<Widget> fileReport() => [
        label('DOSSIER $number   /   COMPLETE'),
        title(c.title),
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
                aspectRatio: 1.8,
                child: Image.asset(c.scene, fit: BoxFit.cover))),
        const SizedBox(height: 8),
        const Text('Atmospheric illustration',
            style: TextStyle(color: Colors.white60, fontSize: 12)),
        panel(Text(c.question)),
        label('THE RECORD   /   ${c.category.toUpperCase()}'),
        const SizedBox(height: 9),
        copy(c.note),
        copy(verdict[c.category]!),
        if (widget.index + 1 < widget.cases.length)
          action('Next case   →', advance)
        else
          action('View campaign progress', archive),
        TextButton(
            onPressed: () => enter(-1), child: const Text('Return to camp'))
      ];
}

extension EraMap on _ExpeditionState {
  Future<void> routeMap() async {
    final next = await showModalBottomSheet<int>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: const Color(0xff24180e),
        builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 26),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      label('EXPEDITION MAP'),
                      title('Through time'),
                      copy(
                          'Choose an era to pick up its first unfinished case.'),
                      for (final era in eras.skip(1)) eraStop(ctx, era)
                    ]))));
    if (mounted && next != null && next != widget.index) widget.switchTo(next);
  }

  Widget eraStop(BuildContext ctx, String era) {
    final group = widget.cases.where((e) => e.era == era).toList();
    if (group.isEmpty) return const SizedBox.shrink();
    final open = group.where((e) => e.saved < e.slots);
    final target = open.isEmpty ? group.first : open.first;
    final visit = () => Navigator.pop(ctx, widget.cases.indexOf(target));
    return IntrinsicHeight(
        child: Row(children: [
      SizedBox(
          width: 34,
          child: Stack(alignment: Alignment.center, children: [
            const VerticalDivider(color: gold),
            ColoredBox(
                color: const Color(0xff24180e),
                child: Icon(
                    open.isEmpty
                        ? Icons.verified
                        : era == c.era
                            ? Icons.explore
                            : Icons.radio_button_unchecked,
                    color: gold))
          ])),
      Expanded(
          child: Card(
              color: const Color(0xff3a2716),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                  onTap: visit,
                  leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(target.scene,
                          width: 46, height: 50, fit: BoxFit.cover)),
                  title: Text(era,
                      style:
                          const TextStyle(fontFamily: 'Cinzel', color: gold)),
                  subtitle: Text(
                      '${group.length - open.length} / ${group.length} complete'),
                  trailing: const Icon(Icons.chevron_right))))
    ]));
  }
}
