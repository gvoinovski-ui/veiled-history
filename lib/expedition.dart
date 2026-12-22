part of 'main.dart';

SharedPreferences? progress;
const _saveKey = 'gobekli.completed';
const _stone = 'assets/stone.jpg', _site = 'assets/site.jpg';
const _names = [
  'The broken relief',
  'Name the bird',
  'The sorting table',
  'A hill of secrets'
];
const _tasks = [
  'Tap a piece beside the gap to slide it. Restore the photograph of Pillar 43.',
  'The relief gives this stone its nickname. Tap the letters to name the large scavenging bird.',
  'Clear the field desk. Tap an exposed word card, then its matching tray. Each stack hides another card.',
  'Four field notes describe the buried buildings. Select the two direct observations. Leave out interpretations of intent.'
];
const _clues = [
  'Pillar 43 carries a large bird beneath three shapes with curved tops. The bird gives the pillar its nickname.',
  'The Vulture Stone also depicts a scorpion. Animal reliefs are one kind of evidence. The material around the pillars holds another clue.',
  'Soil, rubble and bones occur in the fill. Finding all three together raises a question. How did they get there?',
  'Fragments and sediment are visible. A secret order to bury the site would be a claim about motive. The finds alone cannot establish it.'
];
const _notes = [
  'Stone fragments lie inside an enclosure.',
  'The builders wanted to hide a forbidden story.',
  'The community feared the carvings.',
  'Layers of sediment cover parts of the walls.'
];
const _trays = ['Animals', 'Architecture', 'Fill samples'];
const _decks = [
  ['Soil', 'Pillar', 'Vulture'],
  ['Wall', 'Fox', 'Rubble'],
  ['Scorpion', 'Bones', 'Bench']
];
const _answer = {
  'Vulture': 0,
  'Fox': 0,
  'Scorpion': 0,
  'Wall': 1,
  'Bench': 1,
  'Pillar': 1,
  'Soil': 2,
  'Rubble': 2,
  'Bones': 2
};
const _letters = 'URLEVUT';
const _credits =
    'Photographs adapted from Wikimedia Commons.\n\nTeomancimit • Göbekli Tepe, Urfa (resized)\nhttps://commons.wikimedia.org/wiki/File:Göbekli_Tepe,_Urfa.jpg\nhttps://creativecommons.org/licenses/by-sa/3.0/\n\nSue Fleckney • Vulture Stone (square crop and tiles)\nhttps://commons.wikimedia.org/wiki/File:Vulture_Stone,_Gobekli_Tepe,_Sanliurfa,_South-east_Anatolia,_Turkey_(cropped).jpg\nhttps://creativecommons.org/licenses/by-sa/2.0/\n\nEach adapted image retains its respective license.';

class Expedition extends StatefulWidget {
  final List<Chapter> cases;
  const Expedition(this.cases, {super.key});
  @override
  State<Expedition> createState() => _ExpeditionState();
}

class _ExpeditionState extends State<Expedition> {
  late int completed = (progress?.getInt(_saveKey) ?? 0).clamp(0, 4);
  int stage = -1;
  bool solved = false, hint = false;
  String message = '';
  // Scramble by moving the gap through 7, 4, 3, 0, 1, 4.
  List<int> board = [1, 3, 2, 0, 8, 5, 6, 4, 7];
  List<int> picked = [];
  List<int> left = [3, 3, 3], counts = [0, 0, 0];
  int? selected;
  Set<int> notes = {};
  String get word => picked.map((i) => _letters[i]).join();
  void enter(int next) => setState(() {
        stage = next;
        solved = false;
        hint = false;
        message = '';
        board = [1, 3, 2, 0, 8, 5, 6, 4, 7];
        picked = [];
        left = [3, 3, 3];
        counts = [0, 0, 0];
        selected = null;
        notes = {};
      });
  void win() {
    solved = true;
    hint = false;
    message = '';
    if (completed < stage + 1) {
      completed = stage + 1;
      progress?.setInt(_saveKey, completed);
    }
  }

  Widget title(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(text,
          style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 32,
              height: 1.1,
              color: Color(0xffffebcd))));
  Widget copy(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(text,
          style: const TextStyle(
              fontSize: 16, height: 1.5, color: Color(0xffded3bf))));
  Widget label(String text) => Text(text,
      style: const TextStyle(
          fontSize: 12,
          letterSpacing: 1.8,
          color: gold,
          fontWeight: FontWeight.bold));
  Widget action(String text, VoidCallback fn) => FilledButton(
      style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52)),
      onPressed: fn,
      child: Text(text));
  Widget photo(String asset) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(asset,
              fit: BoxFit.cover,
              semanticLabel: asset == _site
                  ? 'Stone enclosures in the excavated hillside'
                  : 'Bird relief on Pillar 43')));
  void openNotes() => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label('FIELD JOURNAL'),
                    title('Göbekli Tepe'),
                    if (completed == 0)
                      copy('Solve a puzzle to collect your first field note.'),
                    for (int i = 0; i < completed; i++) ...[
                      label(_names[i].toUpperCase()),
                      copy(_clues[i])
                    ],
                    const Divider(),
                    const SelectableText(_credits)
                  ]))));
  @override
  Widget build(BuildContext context) => PopScope(
      canPop: stage == -1,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) enter(-1);
      },
      child: Scaffold(
          appBar: AppBar(
              backgroundColor: const Color(0xff151310),
              leading: stage < 0
                  ? const Icon(Icons.visibility_outlined, color: gold)
                  : BackButton(onPressed: () => enter(-1)),
              title: label('VEILED HISTORY'),
              actions: [
                IconButton(
                    tooltip: 'Field journal',
                    icon: const Icon(Icons.auto_stories_outlined),
                    onPressed: openNotes),
                IconButton(
                    tooltip: 'Case archive',
                    icon: const Icon(Icons.menu_book_outlined),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => Timeline(widget.cases))))
              ]),
          body: SafeArea(
              child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: SingleChildScrollView(
                          key: ValueKey('$stage-$solved'),
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: stage < 0
                                  ? home()
                                  : stage == 4
                                      ? report()
                                      : play())))))));
  List<Widget> home() => [
        ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(alignment: Alignment.bottomLeft, children: [
              AspectRatio(
                  aspectRatio: 1.28,
                  child: Image.asset(_site, fit: BoxFit.cover)),
              const Positioned.fill(
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                    Colors.transparent,
                    Color(0xf00c0906)
                  ])))),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('01   /   ANATOLIA     •     9600 BCE'),
                        title('The buried pillars')
                      ]))
            ])),
        const SizedBox(height: 22),
        label('GÖBEKLİ TEPE    /    $completed OF 4'),
        const SizedBox(height: 10),
        LinearProgressIndicator(
            value: completed / 4, color: gold, minHeight: 4),
        const SizedBox(height: 18),
        copy(
            'Who buried the carved pillars? Examine a stone relief and the debris around it to test a story of deliberate concealment.'),
        action(
            completed == 4
                ? 'Read the discovery'
                : completed == 0
                    ? 'Begin investigation'
                    : 'Continue investigation',
            () => enter(completed)),
        const SizedBox(height: 14),
        for (int i = 0; i < 4; i++)
          ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: i <= completed,
              onTap: i <= completed ? () => enter(i) : null,
              leading: Icon(
                  i < completed
                      ? Icons.check_circle_outline
                      : i == completed
                          ? Icons.play_circle_outline
                          : Icons.lock_outline,
                  color: i <= completed ? gold : Colors.grey),
              title: Text(_names[i]),
              trailing: Text(i < completed ? 'Replay' : '0${i + 1}')),
        copy(
            'A fictional field exercise based on real finds. Browse all 350 cases in the archive. Only this chapter is playable.')
      ];
  List<Widget> play() => [
        label('CHAPTER 01    /    PUZZLE ${stage + 1} OF 4'),
        title(_names[stage]),
        if (solved) ...[
          if (stage < 2) photo(_stone),
          label('FIELD NOTE ADDED'),
          const SizedBox(height: 10),
          copy(_clues[stage]),
          action(stage == 3 ? 'Reveal the history' : 'Next puzzle',
              () => enter(stage + 1))
        ] else ...[
          copy(_tasks[stage]),
          ...switch (stage) {
            0 => slide(),
            1 => letters(),
            2 => sortCards(),
            _ => evidence()
          },
          if (message.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(message, style: const TextStyle(color: gold))),
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.spaceBetween, children: [
            TextButton(
                onPressed: () => setState(() => hint = !hint),
                child: Text(hint ? 'Hide hint' : 'Show hint')),
            TextButton(
                onPressed: () => enter(stage),
                child: const Text('Reset puzzle'))
          ]),
          if (hint) ...[
            copy([
              'Use the photograph below as a guide. From the reset position, move the tile above the gap down, then the top left piece right. Follow the left edge down to the middle row.',
              'Starts with V, ends in E. There are two Us.',
              'Send Vulture to Animals, Rubble to Fill samples and Bench to Architecture.',
              'Which statements could a camera record?'
            ][stage]),
            if (stage == 0) photo(_stone)
          ]
        ]
      ];
  List<Widget> slide() => [
        AspectRatio(
            aspectRatio: 1,
            child: Column(children: [
              for (int row = 0; row < 3; row++)
                Expanded(
                    child: Row(children: [
                  for (int i = row * 3; i < row * 3 + 3; i++)
                    Expanded(child: tile(i))
                ]))
            ]))
      ];
  Widget tile(int i) {
    final tile = board[i], gap = board.indexOf(8);
    final legal =
        ((i ~/ 3) - (gap ~/ 3)).abs() + ((i % 3) - (gap % 3)).abs() == 1;
    return GestureDetector(
        key: ValueKey('tile$i'),
        onTap: !legal
            ? null
            : () => setState(() {
                  board[gap] = tile;
                  board[i] = 8;
                  if (board.join() == '012345678') win();
                }),
        child: Container(
            margin: const EdgeInsets.all(1),
            color: const Color(0xff3d3427),
            child: tile == 8
                ? const SizedBox.expand()
                : ClipRect(
                    child: FractionallySizedBox(
                        widthFactor: 3,
                        heightFactor: 3,
                        alignment:
                            Alignment((tile % 3) - 1.0, (tile ~/ 3) - 1.0),
                        child: Image.asset(_stone, fit: BoxFit.fill)))));
  }

  List<Widget> letters() => [
        SizedBox(height: 135, child: Image.asset(_stone)),
        const SizedBox(height: 18),
        Center(
            child: Text(word.padRight(7, '_').split('').join(' '),
                style: const TextStyle(fontSize: 25, color: gold))),
        const SizedBox(height: 16),
        Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < 7; i++)
                OutlinedButton(
                    key: ValueKey('letter$i'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(54, 58)),
                    onPressed: picked.contains(i)
                        ? null
                        : () => setState(() {
                              picked.add(i);
                              message = '';
                              if (word == 'VULTURE')
                                win();
                              else if (picked.length == 7)
                                message =
                                    'Try a different order. Undo a letter or reset.';
                            }),
                    child:
                        Text(_letters[i], style: const TextStyle(fontSize: 19)))
            ]),
        TextButton(
            onPressed: picked.isEmpty
                ? null
                : () => setState(() {
                      picked.removeLast();
                      message = '';
                    }),
            child: const Text('Undo letter'))
      ];
  List<Widget> sortCards() => [
        Row(children: [
          for (int i = 0; i < 3; i++)
            Expanded(
                child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                            backgroundColor: selected == i
                                ? const Color(0xff604523)
                                : const Color(0xff302a22),
                            padding: const EdgeInsets.symmetric(vertical: 26),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8))),
                        onPressed: left[i] == 0
                            ? null
                            : () => setState(() {
                                  selected = i;
                                  message = '';
                                }),
                        child: Text(
                            left[i] == 0
                                ? '—'
                                : '${_decks[i][left[i] - 1]}\n× ${left[i]}',
                            textAlign: TextAlign.center))))
        ]),
        const SizedBox(height: 18),
        for (int i = 0; i < 3; i++)
          OutlinedButton(
              onPressed: selected == null
                  ? null
                  : () => setState(() {
                        final col = selected!,
                            card = _decks[col][left[col] - 1];
                        if (_answer[card] != i) {
                          message = 'That tray doesn’t fit. Try another.';
                          return;
                        }
                        counts[i]++;
                        left[col]--;
                        selected = null;
                        message = '';
                        if (left.every((n) => n == 0)) win();
                      }),
              child: Text('${_trays[i]}   ·   ${counts[i]}/3'))
      ];
  List<Widget> evidence() => [
        for (int i = 0; i < 4; i++)
          CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: notes.contains(i),
              title: Text(_notes[i]),
              onChanged: (on) => setState(() {
                    if (on!) {
                      notes.add(i);
                    } else {
                      notes.remove(i);
                    }
                    message = '';
                  })),
        action(
            'Check evidence',
            () => setState(() {
                  if (notes.length == 2 && notes.containsAll([0, 3])) {
                    win();
                  } else {
                    message =
                        'Choose two things that can be seen in the ground.';
                  }
                }))
      ];
  List<Widget> report() => [
        label('CHAPTER COMPLETE    /    01'),
        title('Who buried the pillars?'),
        photo(_site),
        copy(
            'On a limestone ridge near Şanlıurfa in southeastern Türkiye, people built monumental enclosures from around 9600 BCE. They quarried enormous T-shaped pillars, set them into walls and placed taller pairs near the center. Some pillars bear arms, hands and belts, suggesting human figures.'),
        photo(_stone),
        label('PILLAR 43   /   THE VULTURE STONE'),
        const SizedBox(height: 12),
        copy(
            'A bird spreads its wing near a round carving. Below it sits a scorpion. The stone survives, but its makers left no written explanation. Modern proposals that the animals form a star chart remain speculative.'),
        title('The concealment theory'),
        copy(
            'When excavators found deep deposits inside the enclosures, one explanation was that people had deliberately filled them when their use ended. A more dramatic version imagines the builders hiding dangerous knowledge. Those stories make very different claims about intent.'),
        copy(
            'Broken limestone, animal bones and other material can enter a building through dumping, wall collapse or erosion from higher ground. Different enclosures may have filled in different ways. Even intentional filling would not establish a coordinated effort to keep a secret.'),
        label('VERDICT   /   CONCEALMENT UNPROVEN'),
        const SizedBox(height: 18),
        copy(
            'Further reading • UNESCO World Heritage Centre, Göbekli Tepe (1572) and the German Archaeological Institute’s Tepe Telegrams.'),
        TextButton(
            onPressed: openNotes,
            child: const Text('Field notes & photo credits')),
        action('Return to camp', () => enter(-1))
      ];
}
