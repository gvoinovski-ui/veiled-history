part of 'main.dart';

/// Springs its child into place once. Finite, so widget tests can settle.
Widget pop(Widget child, [int order = 0]) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 300 + 35 * math.min(order, 20)),
    curve: Curves.easeOutBack,
    child: child,
    builder: (_, t, child) => Transform.scale(scale: t, child: child));

/// A chunky stone key that sinks when pressed.
class GameKey extends StatefulWidget {
  const GameKey(this.text, this.onTap, {this.lit = false, super.key});
  final String text;
  final VoidCallback? onTap;
  final bool lit;
  @override
  State<GameKey> createState() => _GameKeyState();
}

class _GameKeyState extends State<GameKey> {
  bool down = false;
  void press(bool v) => setState(() => down = v);
  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return Semantics(
        button: true,
        enabled: on,
        child: GestureDetector(
            onTapDown: on ? (_) => press(true) : null,
            onTapCancel: () => press(false),
            onTapUp: (_) => press(false),
            onTap: widget.onTap == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    widget.onTap!();
                  },
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 80),
                constraints: const BoxConstraints(minWidth: 42, minHeight: 48),
                margin: EdgeInsets.only(top: down ? 5 : 0, bottom: down ? 0 : 5),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: !on ? const Color(0xff4a4238) : widget.lit ? const Color(0xffffd36b) : const Color(0xffecdbb2),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: const Color(0xff7a4f22), offset: Offset(0, down ? 0 : 5))]),
                child: Text(widget.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Cinzel', fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xff2a1a0c))))));
  }
}

/// On-screen alphabet with one slot per letter. No system keyboard.
class LetterPad extends StatefulWidget {
  const LetterPad(this.length, this.send, {super.key});
  final int length;
  final ValueChanged<String> send;
  @override
  State<LetterPad> createState() => _LetterPadState();
}

class _LetterPadState extends State<LetterPad> {
  String word = '';
  void add(String letter) {
    final next = word + letter;
    setState(() => word = next.length == widget.length ? '' : next);
    if (next.length == widget.length) widget.send(next);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, children: [
          for (var i = 0; i < widget.length; i++)
            i < word.length ? pop(tablet(word[i], lit: true)) : tablet('  ')
        ]),
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 4, children: [
          for (final (i, l) in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').indexed)
            pop(GameKey(l, () => add(l), key: ValueKey('key$l')), i),
          GameKey('⌫', word.isEmpty ? null : () => setState(() => word = word.substring(0, word.length - 1)))
        ])
      ]);
}

/// Coin burst shown when a puzzle is solved.
class Burst extends StatelessWidget {
  const Burst({super.key});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      builder: (_, t, __) => SizedBox(
          height: 190,
          child: Stack(alignment: Alignment.center, children: [
            for (var i = 0; i < 24; i++)
              Transform.translate(
                  offset: Offset(math.cos(i * .8) * t * (70 + i * 4), math.sin(i * .8) * t * 90 + t * t * 40),
                  child: Opacity(opacity: 1 - t, child: const Icon(Icons.star, color: gold, size: 22))),
            Transform.scale(
                scale: Curves.elasticOut.transform(t),
                child: Transform.rotate(
                    angle: (1 - t) * math.pi * 2,
                    child: const CustomPaint(size: Size.square(100), painter: Rose()))),
            Positioned(
                bottom: 0,
                child: Transform.scale(
                    scale: Curves.easeOutBack.transform(t),
                    child: const Text('RELIC FOUND!', style: TextStyle(fontFamily: 'Cinzel', fontSize: 26, color: gold))))
          ])));
}
